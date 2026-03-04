-- =============================================================================
-- 02_refresh.sql
-- Atualização (refresh) da camada Gold
-- =============================================================================
-- Execute este script sempre que novos dados forem carregados na Silver
-- e for necessário atualizar os agregados da Gold.
--
-- Custo estimado do refresh: ~231 ms (equivalente ao Plano 5 — Silver)
-- =============================================================================

BEGIN;

TRUNCATE TABLE gold.monthly_orders;

INSERT INTO gold.monthly_orders (
    month,
    total_orders,
    gmv,
    total_freight,
    avg_order_value,
    avg_freight_per_order
)
SELECT
    DATE_TRUNC('month', o.order_purchase_timestamp
        AT TIME ZONE 'America/Sao_Paulo')             AS month,
    COUNT(DISTINCT o.order_id)                        AS total_orders,
    SUM(oi.price)                                     AS gmv,
    SUM(oi.freight_value)                             AS total_freight,
    ROUND(SUM(oi.price) /
        NULLIF(COUNT(DISTINCT o.order_id), 0), 2)    AS avg_order_value,
    ROUND(SUM(oi.freight_value) /
        NULLIF(COUNT(DISTINCT o.order_id), 0), 2)    AS avg_freight_per_order
FROM silver.orders o
JOIN silver.order_items oi
    ON o.order_id = oi.order_id
GROUP BY 1
ORDER BY 1;

COMMIT;


-- -----------------------------------------------------------------------------
-- Confirmar refresh
-- -----------------------------------------------------------------------------

SELECT COUNT(*) AS total_meses, MAX(loaded_at) AS ultima_carga
FROM gold.monthly_orders;
