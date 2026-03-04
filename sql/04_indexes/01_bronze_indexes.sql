-- =============================================================================
-- 01_bronze_indexes.sql
-- Índices da camada Bronze
-- =============================================================================
-- Contexto: índices criados durante o processo de otimização de performance.
-- Impacto documentado no EXPLAIN ANALYZE — Plano 2 (596 ms vs 677 ms baseline)
-- =============================================================================

-- Índice no order_id de orders (suporte ao Hash Join)
CREATE INDEX IF NOT EXISTS idx_bronze_orders_order_id
    ON bronze.orders(order_id);

-- Índice no order_id de order_items (suporte ao Hash Join)
CREATE INDEX IF NOT EXISTS idx_bronze_order_items_order_id
    ON bronze.order_items(order_id);

-- Índice funcional em order_purchase_timestamp
-- Permite ao otimizador usar estatísticas de distribuição mensal,
-- eliminando o Sort com external merge em disco (21 MB → 0)
CREATE INDEX IF NOT EXISTS idx_bronze_orders_purchase_month
    ON bronze.orders (DATE_TRUNC('month', order_purchase_timestamp));
