-- =============================================================================
-- 01_load_orders.sql
-- Carga da camada Silver — tabela orders
-- =============================================================================
-- Transformações aplicadas:
--   - TRIM nos campos de ID (remove espaços acidentais)
--   - CHAR(32) fixo para order_id e customer_id (elimina cast ::text no JOIN)
--   - LOWER no order_status (padronização de valores)
--   - AT TIME ZONE 'America/Sao_Paulo' nos timestamps (fuso horário correto)
--   - Filtro WHERE order_id IS NOT NULL (rejeita registros sem chave)
-- =============================================================================

INSERT INTO silver.orders (
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
)
SELECT
    TRIM(order_id)::CHAR(32),
    TRIM(customer_id)::CHAR(32),
    LOWER(TRIM(order_status)),
    order_purchase_timestamp      AT TIME ZONE 'America/Sao_Paulo',
    order_approved_at             AT TIME ZONE 'America/Sao_Paulo',
    order_delivered_carrier_date  AT TIME ZONE 'America/Sao_Paulo',
    order_delivered_customer_date AT TIME ZONE 'America/Sao_Paulo',
    order_estimated_delivery_date AT TIME ZONE 'America/Sao_Paulo'
FROM bronze.orders
WHERE order_id IS NOT NULL;


-- -----------------------------------------------------------------------------
-- Validação da carga
-- -----------------------------------------------------------------------------

SELECT 'silver.orders' AS tabela, COUNT(*) AS registros FROM silver.orders
UNION ALL
SELECT 'bronze.orders',            COUNT(*)              FROM bronze.orders;

-- Resultado esperado: contagens idênticas (99.441)
