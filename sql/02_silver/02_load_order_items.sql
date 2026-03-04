-- =============================================================================
-- 02_load_order_items.sql
-- Carga da camada Silver — tabela order_items
-- =============================================================================
-- Transformações aplicadas:
--   - SELECT DISTINCT para eliminar duplicatas oriundas da Bronze
--   - TRIM + CHAR(32) nos campos de ID
--   - ROUND(..., 2) em price e freight_value (precisão monetária)
--   - AT TIME ZONE 'America/Sao_Paulo' no shipping_limit_date
--   - Filtros WHERE para rejeitar registros sem chave primária
-- =============================================================================
-- ATENÇÃO: a constraint PK (order_id, order_item_id) garante integridade.
-- Se o INSERT falhar com "duplicate key", verifique duplicatas na Bronze:
--
--   SELECT order_id, order_item_id, COUNT(*)
--   FROM bronze.order_items
--   GROUP BY order_id, order_item_id
--   HAVING COUNT(*) > 1;
-- =============================================================================

INSERT INTO silver.order_items (
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,
    price,
    freight_value
)
SELECT DISTINCT
    TRIM(order_id)::CHAR(32),
    order_item_id,
    TRIM(product_id)::CHAR(32),
    TRIM(seller_id)::CHAR(32),
    shipping_limit_date AT TIME ZONE 'America/Sao_Paulo',
    ROUND(price::NUMERIC, 2),
    ROUND(freight_value::NUMERIC, 2)
FROM bronze.order_items
WHERE order_id      IS NOT NULL
  AND order_item_id IS NOT NULL;


-- -----------------------------------------------------------------------------
-- Validação da carga
-- -----------------------------------------------------------------------------

SELECT 'silver.order_items' AS tabela, COUNT(*) AS registros FROM silver.order_items
UNION ALL
SELECT 'bronze.order_items',            COUNT(*)              FROM bronze.order_items;

-- Resultado esperado:
--   silver.order_items  →  112.650  (deduplicado)
--   bronze.order_items  →  337.950  (triplicatas da ingestão)
