-- =============================================================================
-- 02_create_tables.sql
-- DDL completo de todas as tabelas: Bronze, Silver e Gold
-- =============================================================================


-- -----------------------------------------------------------------------------
-- BRONZE — dados crus, sem constraints, tipos permissivos
-- -----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS bronze.orders (
    order_id                       VARCHAR(50),
    customer_id                    VARCHAR,
    order_status                   VARCHAR,
    order_purchase_timestamp       TIMESTAMP WITHOUT TIME ZONE,
    order_approved_at              TIMESTAMP WITHOUT TIME ZONE,
    order_delivered_carrier_date   TIMESTAMP WITHOUT TIME ZONE,
    order_delivered_customer_date  TIMESTAMP WITHOUT TIME ZONE,
    order_estimated_delivery_date  TIMESTAMP WITHOUT TIME ZONE
);

CREATE TABLE IF NOT EXISTS bronze.order_items (
    order_id             VARCHAR(50),
    order_item_id        INTEGER,
    product_id           VARCHAR,
    seller_id            VARCHAR,
    shipping_limit_date  TIMESTAMP WITHOUT TIME ZONE,
    price                NUMERIC,
    freight_value        NUMERIC
);


-- -----------------------------------------------------------------------------
-- SILVER — dados tratados, tipados e com integridade referencial
-- -----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS silver.orders (
    order_id                       CHAR(32)                  NOT NULL,
    customer_id                    CHAR(32),
    order_status                   VARCHAR(20),
    order_purchase_timestamp       TIMESTAMP WITH TIME ZONE,
    order_approved_at              TIMESTAMP WITH TIME ZONE,
    order_delivered_carrier_date   TIMESTAMP WITH TIME ZONE,
    order_delivered_customer_date  TIMESTAMP WITH TIME ZONE,
    order_estimated_delivery_date  TIMESTAMP WITH TIME ZONE,
    CONSTRAINT pk_silver_orders PRIMARY KEY (order_id)
);

CREATE TABLE IF NOT EXISTS silver.order_items (
    order_id             CHAR(32)     NOT NULL,
    order_item_id        INTEGER      NOT NULL,
    product_id           CHAR(32),
    seller_id            CHAR(32),
    shipping_limit_date  TIMESTAMP WITH TIME ZONE,
    price                NUMERIC(10,2),
    freight_value        NUMERIC(10,2),
    CONSTRAINT pk_silver_order_items  PRIMARY KEY (order_id, order_item_id),
    CONSTRAINT fk_silver_items_orders FOREIGN KEY (order_id)
        REFERENCES silver.orders(order_id)
);


-- -----------------------------------------------------------------------------
-- GOLD — agregados materializados para consulta direta
-- -----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS gold.monthly_orders (
    month                  TIMESTAMP WITH TIME ZONE,
    total_orders           BIGINT,
    gmv                    NUMERIC(12,2),
    total_freight          NUMERIC(12,2),
    avg_order_value        NUMERIC(12,2),
    avg_freight_per_order  NUMERIC(12,2),
    loaded_at              TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
