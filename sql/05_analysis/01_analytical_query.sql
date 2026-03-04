-- =============================================================================
-- 01_analytical_query.sql
-- Query analítica base — executada nas três camadas para benchmark
-- =============================================================================
-- Esta query calcula mensalmente:
--   - total de pedidos distintos
--   - GMV (Gross Merchandise Value)
--   - total de frete
--
-- Resultados de performance por camada (EXPLAIN ANALYZE):
--   Bronze  baseline  →  677 ms  (external merge 21 MB em disco)
--   Bronze  otimizado →  596 ms  (índice funcional + work_mem 64MB)
--   Silver  otimizado →  231 ms  (modelagem + dedup + ANALYZE)
--   Gold               →  0.024 ms (leitura direta dos 24 agregados)
-- =============================================================================


-- -----------------------------------------------------------------------------
-- BRONZE — query base (sem otimizações)
-- -----------------------------------------------------------------------------

EXPLAIN ANALYZE
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp)  AS month,
    COUNT(DISTINCT o.order_id)                        AS total_orders,
    SUM(oi.price)                                     AS gmv,
    SUM(oi.freight_value)                             AS total_freight
FROM bronze.orders o
JOIN bronze.order_items oi
    ON o.order_id = oi.order_id
GROUP BY 1
ORDER BY 1;


-- -----------------------------------------------------------------------------
-- SILVER — query com fuso horário correto (TIMESTAMP WITH TIME ZONE)
-- Execute após: SET work_mem = '64MB';
-- -----------------------------------------------------------------------------

SET work_mem = '64MB';

EXPLAIN ANALYZE
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp
        AT TIME ZONE 'America/Sao_Paulo')             AS month,
    COUNT(DISTINCT o.order_id)                        AS total_orders,
    SUM(oi.price)                                     AS gmv,
    SUM(oi.freight_value)                             AS total_freight
FROM silver.orders o
JOIN silver.order_items oi
    ON o.order_id = oi.order_id
GROUP BY 1
ORDER BY 1;


-- -----------------------------------------------------------------------------
-- GOLD — leitura direta dos agregados materializados
-- -----------------------------------------------------------------------------

EXPLAIN ANALYZE
SELECT
    month,
    total_orders,
    gmv,
    total_freight,
    avg_order_value,
    avg_freight_per_order
FROM gold.monthly_orders
ORDER BY month;
