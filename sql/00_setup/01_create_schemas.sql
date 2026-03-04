-- =============================================================================
-- 01_create_schemas.sql
-- Criação dos schemas da arquitetura em camadas
-- =============================================================================
-- Arquitetura:
--   bronze  → dados crus (raw ingestion)
--   silver  → dados tratados, tipados e deduplicados
--   gold    → agregados materializados para consulta direta
-- =============================================================================

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;
