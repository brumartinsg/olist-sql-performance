-- =============================================================================
-- 02_silver_indexes.sql
-- Índices da camada Silver
-- =============================================================================
-- ATENÇÃO: a coluna order_purchase_timestamp na Silver é TIMESTAMP WITH TIME ZONE.
-- O DATE_TRUNC sobre esse tipo é STABLE (não IMMUTABLE) pois depende do fuso
-- horário da sessão. Para criar um índice funcional, é necessário fixar o fuso
-- explicitamente com AT TIME ZONE, tornando a expressão determinística.
--
-- Resultado observado: com apenas 112.650 linhas, o otimizador optou por
-- Seq Scan mesmo com o índice disponível — custo do Seq Scan é inferior ao
-- custo de navegação pelo índice nesse volume. Índice ignorado pelo planner.
-- O ganho de performance no Plano 5 veio do ANALYZE, não do índice.
-- =============================================================================

-- Índice funcional com fuso fixo (resolve o erro IMMUTABLE)
CREATE INDEX IF NOT EXISTS idx_silver_orders_purchase_month
    ON silver.orders (
        DATE_TRUNC('month', order_purchase_timestamp AT TIME ZONE 'America/Sao_Paulo')
    );

-- Atualizar estatísticas após criação do índice
-- Obrigatório após cargas manuais via INSERT para corrigir estimativas do otimizador
ANALYZE silver.orders;
ANALYZE silver.order_items;
