-- Regional Sales & Marketing BI | PostgreSQL 16
-- Analytics dimensional-model DDL.
-- Data loading is intentionally separate; see sql/README.md for load order.

CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE IF NOT EXISTS analytics.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    day_number SMALLINT,
    day_name TEXT,
    day_of_week SMALLINT,
    week_number SMALLINT,
    month_number SMALLINT,
    month_name TEXT,
    quarter_number SMALLINT,
    year_number SMALLINT,
    is_weekend BOOLEAN
);

CREATE TABLE IF NOT EXISTS analytics.dim_customer (
    customer_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id VARCHAR(20) UNIQUE NOT NULL,
    gender TEXT,
    age SMALLINT,
    age_group TEXT,
    state TEXT,
    city TEXT,
    customer_segment TEXT,
    preferred_device TEXT,
    preferred_payment_method TEXT,
    acquisition_channel TEXT,
    customer_status TEXT,
    loyalty_tier TEXT
);

CREATE TABLE IF NOT EXISTS analytics.dim_product (
    product_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id VARCHAR(20) UNIQUE NOT NULL,
    product_name TEXT,
    category TEXT,
    subcategory TEXT,
    brand TEXT,
    product_type TEXT,
    product_launch_date DATE,
    discount_range TEXT
);

CREATE TABLE IF NOT EXISTS analytics.dim_campaign (
    campaign_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    campaign_id VARCHAR(30) UNIQUE NOT NULL,
    campaign_name TEXT,
    channel TEXT,
    campaign_type TEXT,
    target_segment TEXT,
    campaign_start_date DATE,
    campaign_end_date DATE,
    discount_percentage NUMERIC(5,2)
);

CREATE TABLE IF NOT EXISTS analytics.fact_orders (
    order_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id VARCHAR(30) UNIQUE NOT NULL,
    customer_key INTEGER NOT NULL REFERENCES analytics.dim_customer(customer_key),
    order_date_key INTEGER NOT NULL REFERENCES analytics.dim_date(date_key),
    campaign_key INTEGER REFERENCES analytics.dim_campaign(campaign_key),
    order_status TEXT,
    shipping_method TEXT,
    delivery_city TEXT,
    delivery_state TEXT,
    marketing_channel TEXT,
    coupon_code TEXT,
    discount_percentage NUMERIC(5,2),
    subtotal NUMERIC(14,2),
    shipping_fee NUMERIC(14,2),
    tax_amount NUMERIC(14,2),
    final_amount NUMERIC(14,2)
);

CREATE TABLE IF NOT EXISTS analytics.fact_order_items (
    order_item_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_item_id VARCHAR(30) UNIQUE NOT NULL,
    order_id VARCHAR(30) NOT NULL REFERENCES analytics.fact_orders(order_id),
    product_key INTEGER NOT NULL REFERENCES analytics.dim_product(product_key),
    order_date_key INTEGER NOT NULL REFERENCES analytics.dim_date(date_key),
    customer_key INTEGER NOT NULL REFERENCES analytics.dim_customer(customer_key),
    quantity INTEGER,
    unit_price NUMERIC(14,2),
    discount_percentage NUMERIC(5,2),
    item_revenue NUMERIC(14,2),
    item_cost NUMERIC(14,2),
    profit NUMERIC(14,2)
);

CREATE TABLE IF NOT EXISTS analytics.fact_payments (
    payment_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_id VARCHAR(30) UNIQUE NOT NULL,
    order_id VARCHAR(30) NOT NULL REFERENCES analytics.fact_orders(order_id),
    order_date_key INTEGER NOT NULL REFERENCES analytics.dim_date(date_key),
    payment_date DATE,
    payment_method TEXT,
    payment_status TEXT,
    amount_paid NUMERIC(14,2),
    transaction_fee NUMERIC(14,2),
    refund_amount NUMERIC(14,2)
);

CREATE TABLE IF NOT EXISTS analytics.fact_shipments (
    shipment_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipment_id VARCHAR(30) UNIQUE NOT NULL,
    order_id VARCHAR(30) NOT NULL REFERENCES analytics.fact_orders(order_id),
    order_date_key INTEGER NOT NULL REFERENCES analytics.dim_date(date_key),
    dispatch_date DATE,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    warehouse_city TEXT,
    delivery_city TEXT,
    shipping_method TEXT,
    delivery_days INTEGER,
    delivery_status TEXT,
    delayed_flag BOOLEAN
);

CREATE TABLE IF NOT EXISTS analytics.fact_returns (
    return_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    return_id VARCHAR(30) UNIQUE NOT NULL,
    order_id VARCHAR(30) NOT NULL REFERENCES analytics.fact_orders(order_id),
    customer_key INTEGER NOT NULL REFERENCES analytics.dim_customer(customer_key),
    product_key INTEGER NOT NULL REFERENCES analytics.dim_product(product_key),
    return_date DATE,
    return_reason TEXT,
    refund_amount NUMERIC(14,2),
    return_status TEXT
);

CREATE TABLE IF NOT EXISTS analytics.fact_reviews (
    review_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    review_id VARCHAR(30) UNIQUE NOT NULL,
    order_id VARCHAR(30) NOT NULL REFERENCES analytics.fact_orders(order_id),
    customer_key INTEGER NOT NULL REFERENCES analytics.dim_customer(customer_key),
    product_key INTEGER NOT NULL REFERENCES analytics.dim_product(product_key),
    review_date DATE,
    rating SMALLINT,
    review_sentiment TEXT,
    verified_purchase BOOLEAN
);

CREATE TABLE IF NOT EXISTS analytics.fact_marketing_campaigns (
    campaign_key INTEGER PRIMARY KEY REFERENCES analytics.dim_campaign(campaign_key),
    conversions INTEGER,
    revenue_generated NUMERIC(16,2),
    impressions BIGINT,
    clicks BIGINT,
    campaign_cost NUMERIC(16,2),
    roi NUMERIC(10,3)
);

-- Useful join / filter indexes (safe to create repeatedly).
CREATE INDEX IF NOT EXISTS idx_fact_orders_customer
    ON analytics.fact_orders(customer_key);
CREATE INDEX IF NOT EXISTS idx_fact_orders_date
    ON analytics.fact_orders(order_date_key);
CREATE INDEX IF NOT EXISTS idx_fact_order_items_product
    ON analytics.fact_order_items(product_key);
CREATE INDEX IF NOT EXISTS idx_fact_order_items_date
    ON analytics.fact_order_items(order_date_key);
CREATE INDEX IF NOT EXISTS idx_fact_payments_order
    ON analytics.fact_payments(order_id);
CREATE INDEX IF NOT EXISTS idx_fact_shipments_order
    ON analytics.fact_shipments(order_id);
