# SQL Performance Optimization — Olist E-commerce

Projeto de otimização de performance em SQL utilizando o dataset público do [Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), e-commerce brasileiro.

O objetivo é demonstrar na prática como diagnosticar e resolver gargalos de performance em consultas analíticas no PostgreSQL, através de uma abordagem incremental e mensurável — desde a query bruta até a arquitetura em camadas Bronze / Silver / Gold.

---

## Resultado Final

| Plano | Camada | Otimização | Execution Time |
|---|---|---|---|
| 1 — Baseline | Bronze | Nenhuma | 677 ms |
| 2 — Índice + work_mem | Bronze | Índice funcional + 64MB | 596 ms |
| 3 — VARCHAR(50) | Bronze | Padronização de tipos | 599 ms |
| 4 — Silver | Silver | Modelagem + dedup + work_mem | 234 ms |
| 5 — Silver + ANALYZE | Silver | Índice AT TIME ZONE + ANALYZE | 231 ms |
| **6 — Gold** | **Gold** | **Agregação materializada** | **0.024 ms** |

> Redução total de **677 ms → 0.024 ms (-99.99%)** do baseline até a camada Gold.

---

## Stack

- **PostgreSQL 16** — banco de dados relacional
- **Docker** — isolamento do ambiente
- **VS Code + SQLTools** — execução e análise de queries
- **Dataset** — [Olist Brazilian E-commerce (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

---

## Arquitetura

```
Bronze  →  dados crus (raw ingestion via COPY)
Silver  →  dados tratados, tipados e deduplicados
Gold    →  agregados materializados para consulta direta
```

---

## Estrutura do Repositório

```
sql-performance-optimization-olist/
│
├── data/
│   └── raw/                           ← CSVs do dataset (não versionados — ver abaixo)
│
├── sql/
│   ├── 00_setup/
│   │   ├── 01_create_schemas.sql      ← CREATE SCHEMA bronze / silver / gold
│   │   └── 02_create_tables.sql       ← DDL completo de todas as tabelas
│   │
│   ├── 01_bronze/
│   │   └── 01_ingest.sql              ← COPY dos CSVs para a Bronze
│   │
│   ├── 02_silver/
│   │   ├── 01_load_orders.sql         ← INSERT silver.orders (com transformações)
│   │   └── 02_load_order_items.sql    ← INSERT silver.order_items (com DISTINCT)
│   │
│   ├── 03_gold/
│   │   ├── 01_load_monthly_orders.sql ← INSERT gold.monthly_orders
│   │   └── 02_refresh.sql             ← TRUNCATE + INSERT para atualização
│   │
│   ├── 04_indexes/
│   │   ├── 01_bronze_indexes.sql      ← Índices da Bronze
│   │   └── 02_silver_indexes.sql      ← Índice funcional AT TIME ZONE + ANALYZE
│   │
│   └── 05_analysis/
│       └── 01_analytical_query.sql    ← Query base executada nas 3 camadas
│
├── explain_analyze/                   ← JSONs do EXPLAIN ANALYZE por plano
│   ├── 01_bronze_baseline.json
│   ├── 02_bronze_index_workmem.json
│   ├── 03_bronze_varchar.json
│   ├── 04_silver_workmem.json
│   ├── 05_silver_analyze.json
│   └── 06_gold.json
│
├── docs/
│   └── relatorio.docx                 ← Relatório completo do projeto
│
├── docker-compose.yml
├── .gitignore
└── README.md
```

---

## Como Reproduzir

### 1. Pré-requisitos

- Docker instalado
- Dataset do Olist baixado do [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

### 2. Configurar o ambiente

```bash
# Subir o container PostgreSQL
docker-compose up -d

# Confirmar que está rodando
docker ps
```

### 3. Copiar os CSVs para o container

Coloque os arquivos abaixo em `data/raw/`:
- `olist_orders_dataset.csv`
- `olist_order_items_dataset.csv`

```bash
docker cp data/raw/olist_orders_dataset.csv <container>:/data/raw/
docker cp data/raw/olist_order_items_dataset.csv <container>:/data/raw/
```

### 4. Executar os scripts na sequência

```sql
-- Setup
\i sql/00_setup/01_create_schemas.sql
\i sql/00_setup/02_create_tables.sql

-- Bronze
\i sql/01_bronze/01_ingest.sql

-- Silver
\i sql/02_silver/01_load_orders.sql
\i sql/02_silver/02_load_order_items.sql

-- Índices
\i sql/04_indexes/01_bronze_indexes.sql
\i sql/04_indexes/02_silver_indexes.sql

-- Gold
\i sql/03_gold/01_load_monthly_orders.sql

-- Análise
\i sql/05_analysis/01_analytical_query.sql
```

---

## Principais Aprendizados

- O maior ganho de performance veio da **modelagem**, não de índices ou tuning. A Silver eliminou triplicatas e reduziu o volume processado em 3x
- `work_mem` isolado não resolve gargalos de Sort quando a coluna não tem estatísticas adequadas — o índice funcional foi necessário para mudar a estratégia do otimizador
- `TIMESTAMP WITH TIME ZONE` impede índices `IMMUTABLE` com `DATE_TRUNC` — a solução é fixar o fuso via `AT TIME ZONE` na expressão do índice
- `ANALYZE` é obrigatório após cargas manuais via `INSERT` — sem ele o otimizador trabalha com estimativas incorretas
- O maior ganho absoluto veio de uma decisão de arquitetura — a camada Gold materializou os agregados e reduziu o Execution Time de 677 ms para 0.024 ms, aplicando o princípio **compute once, read many**
- Constraints de PK e FK na Silver não são apenas boas práticas — elas atuam como barreira de qualidade, impedindo dados corrompidos de propagarem para camadas superiores

---

## Documentação

O relatório completo com análise de todos os planos de execução, comparativos e decisões técnicas está disponível em [`docs/relatorio.docx`](docs/relatorio.docx).
