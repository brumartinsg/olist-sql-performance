-- =============================================================================
-- 01_load_monthly_orders.sql
-- Carga da camada Gold — tabela monthly_orders
-- =============================================================================
-- Materializa a query analítica mensal a partir da Silver.
-- O custo computacional (JOIN + GROUP BY + agregações) é pago uma única vez
-- na carga — consultas posteriores leem diretamente as 24 linhas agregadas.
--
-- Métricas geradas:
--   total_orders          → pedidos distintos por mês
--   gmv                   → Gross Merchandise Value (soma dos preços)
--   total_freight         → soma do frete
--   avg_order_value       → ticket médio por pedido
--   avg_freight_per_order → frete médio por pedido
--   loaded_at             → timestamp da última carga (preenchido via DEFAULT)
-- =============================================================================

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


-- -----------------------------------------------------------------------------
-- Validação da carga
-- -----------------------------------------------------------------------------

SELECT
    month,
    total_orders,
    gmv,
    total_freight,
    avg_order_value,
    avg_freight_per_order,
    loaded_at
FROM gold.monthly_orders
ORDER BY month;

-- Resultado esperado: 24 linhas (meses de set/2016 a ago/2018)
