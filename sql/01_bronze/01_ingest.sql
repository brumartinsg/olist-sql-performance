-- =============================================================================
-- 01_ingest.sql
-- Ingestão dos dados crus na camada Bronze via COPY
-- =============================================================================
-- Pré-requisito: arquivos CSV disponíveis em /data/raw/ dentro do container
-- Executar via: docker exec -it <container> psql -U olist_user -d olist_db
-- =============================================================================

COPY bronze.orders
FROM '/data/raw/olist_orders_dataset.csv'
DELIMITER ','
CSV HEADER;

COPY bronze.order_items
FROM '/data/raw/olist_order_items_dataset.csv'
DELIMITER ','
CSV HEADER;


-- -----------------------------------------------------------------------------
-- Validação da carga
-- -----------------------------------------------------------------------------

SELECT 'bronze.orders'      AS tabela, COUNT(*) AS registros FROM bronze.orders
UNION ALL
SELECT 'bronze.order_items',            COUNT(*)              FROM bronze.order_items;

-- Resultado esperado:
--   bronze.orders       →  99.441
--   bronze.order_items  →  112.650 (dataset original, sem duplicatas)
--
-- ATENÇÃO: se bronze.order_items retornar 337.950, o arquivo foi carregado
-- 3 vezes sem TRUNCATE prévio. Corrija com:
--   TRUNCATE bronze.order_items;
--   (execute o COPY novamente)
