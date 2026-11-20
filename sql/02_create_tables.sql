-- Run once while connected to olist. Import CSVs after this script.
BEGIN;

DO $$
BEGIN
    IF current_database() <> 'olist' THEN
        RAISE EXCEPTION 'Select the olist database before running this script';
    END IF;
END;
$$;

-- 0. olist_customers_dataset.csv
CREATE SCHEMA IF NOT EXISTS core;
CREATE TABLE core.customers (
    customer_id              text PRIMARY KEY,
    customer_unique_id       text,
    customer_zip_code_prefix text,
    customer_city            text,
    customer_state           text
);


-- 1. olist_products_dataset.csv
-- The source deliberately retains the spellings *_lenght.
-- NUMERIC accepts CSV numbers represented with a decimal point.
CREATE TABLE core.products (
    product_id                  text PRIMARY KEY,
    product_category_name       text,
    product_name_lenght          numeric(12, 0),
    product_description_lenght   numeric(12, 0),
    product_photos_qty           numeric(12, 0),
    product_weight_g            numeric(12, 2),
    product_length_cm           numeric(12, 2),
    product_height_cm           numeric(12, 2),
    product_width_cm            numeric(12, 2)
);

-- 2. olist_sellers_dataset.csv
CREATE TABLE core.sellers (
    seller_id               text PRIMARY KEY,
    seller_zip_code_prefix  text,
    seller_city             text,
    seller_state            text
);

-- 3. olist_orders_dataset.csv
-- Preserve source timestamps; cast the estimated delivery timestamp to DATE
-- when calculating whether delivery missed its promised calendar day.
CREATE TABLE core.orders (
    order_id                        text PRIMARY KEY,
    customer_id                     text NOT NULL
        REFERENCES core.customers(customer_id),
    order_status                    text,
    order_purchase_timestamp        timestamp,
    order_approved_at               timestamp,
    order_delivered_carrier_date    timestamp,
    order_delivered_customer_date   timestamp,
    order_estimated_delivery_date   timestamp
);

-- 4. olist_order_items_dataset.csv
CREATE TABLE core.order_items (
    order_id            text REFERENCES core.orders(order_id),
    order_item_id       integer,
    product_id          text NOT NULL REFERENCES core.products(product_id),
    seller_id           text NOT NULL REFERENCES core.sellers(seller_id),
    shipping_limit_date timestamp,
    price               numeric(12, 2),
    freight_value       numeric(12, 2),
    PRIMARY KEY (order_id, order_item_id)
);

-- 5. olist_order_payments_dataset.csv
CREATE TABLE core.payments (
    order_id                text REFERENCES core.orders(order_id),
    payment_sequential      integer,
    payment_type            text,
    payment_installments    integer,
    payment_value           numeric(12, 2),
    PRIMARY KEY (order_id, payment_sequential)
);

-- 6. olist_order_reviews_dataset.csv
-- Keep every source review record. The source review_id is not our primary key.
-- In DBeaver import mapping, leave review_row_id UNMAPPED: PostgreSQL generates it.
CREATE TABLE core.reviews (
    review_id               text,
    order_id                text NOT NULL REFERENCES core.orders(order_id),
    review_score            integer,
    review_comment_title    text,
    review_comment_message  text,
    review_creation_date    timestamp,
    review_answer_timestamp timestamp,
    review_row_id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY
);

COMMENT ON TABLE core.customers IS
    'Source customer profiles; customer_unique_id identifies repeat buyers.';
COMMENT ON TABLE core.products IS 'One row per source product.';
COMMENT ON TABLE core.sellers IS 'One row per seller.';
COMMENT ON TABLE core.orders IS 'One row per order.';
COMMENT ON TABLE core.order_items IS 'One row per order item; an order may have several sellers.';
COMMENT ON TABLE core.payments IS 'One row per payment sequence within an order.';
COMMENT ON TABLE core.reviews IS 'Source review records; potentially multiple records per order.';
COMMENT ON COLUMN core.reviews.review_row_id IS
    'Generated technical key; not present in the CSV. Do not map an input column to it.';

COMMIT;
