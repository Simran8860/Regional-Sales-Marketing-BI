-- Regional Sales & Marketing BI | PostgreSQL 16
-- Raw landing and typed staging table definitions.
-- Import source CSVs into raw tables first; then populate staging using
-- explicit casts and NULLIF(TRIM(...), '') as demonstrated in the build log.

CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;

-- RAW: preserve source values as text for auditable ingestion.
CREATE TABLE IF NOT EXISTS raw.customers (
 customer_id TEXT, customer_signup_date TEXT, gender TEXT, age TEXT,
 age_group TEXT, state TEXT, city TEXT, pincode_prefix TEXT,
 customer_segment TEXT, preferred_device TEXT, preferred_payment_method TEXT,
 acquisition_channel TEXT, total_orders TEXT, total_spend TEXT,
 last_order_date TEXT, average_order_value TEXT, customer_status TEXT,
 loyalty_tier TEXT
);

CREATE TABLE IF NOT EXISTS raw.products (
 product_id TEXT, product_name TEXT, category TEXT, subcategory TEXT,
 brand TEXT, price TEXT, cost_price TEXT, discount_range TEXT,
 rating_average TEXT, rating_count TEXT, stock_quantity TEXT,
 product_launch_date TEXT, product_type TEXT, return_rate_baseline TEXT
);

CREATE TABLE IF NOT EXISTS raw.orders (
 order_id TEXT, customer_id TEXT, order_date TEXT, order_time TEXT,
 order_status TEXT, shipping_method TEXT, delivery_city TEXT,
 delivery_state TEXT, coupon_code TEXT, discount_percentage TEXT,
 marketing_channel TEXT, subtotal TEXT, shipping_fee TEXT,
 tax_amount TEXT, final_amount TEXT, campaign_id TEXT
);

CREATE TABLE IF NOT EXISTS raw.order_items (
 order_item_id TEXT, order_id TEXT, product_id TEXT, quantity TEXT,
 unit_price TEXT, discount_percentage TEXT, item_revenue TEXT,
 item_cost TEXT, profit TEXT
);

CREATE TABLE IF NOT EXISTS raw.payments (
 payment_id TEXT, order_id TEXT, payment_date TEXT, payment_method TEXT,
 payment_status TEXT, amount_paid TEXT, transaction_fee TEXT, refund_amount TEXT
);

CREATE TABLE IF NOT EXISTS raw.shipments (
 shipment_id TEXT, order_id TEXT, warehouse_city TEXT, delivery_city TEXT,
 shipping_method TEXT, dispatch_date TEXT, expected_delivery_date TEXT,
 actual_delivery_date TEXT, delivery_days TEXT, delivery_status TEXT,
 delayed_flag TEXT
);

CREATE TABLE IF NOT EXISTS raw.returns (
 return_id TEXT, order_id TEXT, customer_id TEXT, product_id TEXT,
 return_date TEXT, return_reason TEXT, refund_amount TEXT, return_status TEXT
);

CREATE TABLE IF NOT EXISTS raw.customer_reviews (
 review_id TEXT, order_id TEXT, customer_id TEXT, product_id TEXT,
 review_date TEXT, rating TEXT, review_sentiment TEXT, verified_purchase TEXT
);

CREATE TABLE IF NOT EXISTS raw.marketing_campaigns (
 campaign_id TEXT, campaign_name TEXT, channel TEXT, campaign_start_date TEXT,
 campaign_end_date TEXT, campaign_type TEXT, target_segment TEXT,
 discount_percentage TEXT, conversions TEXT, revenue_generated TEXT,
 impressions TEXT, clicks TEXT, campaign_cost TEXT, roi TEXT
);

-- STAGING: typed columns. Transformations/load statements are deliberately
-- kept separate from DDL so imports and casts can be checked independently.
CREATE TABLE IF NOT EXISTS staging.customers (
 customer_id VARCHAR(20), customer_signup_date DATE, gender TEXT, age SMALLINT,
 age_group TEXT, state TEXT, city TEXT, pincode_prefix TEXT,
 customer_segment TEXT, preferred_device TEXT, preferred_payment_method TEXT,
 acquisition_channel TEXT, total_orders INTEGER, total_spend NUMERIC(14,2),
 last_order_date DATE, average_order_value NUMERIC(14,2),
 customer_status TEXT, loyalty_tier TEXT
);

CREATE TABLE IF NOT EXISTS staging.products (
 product_id VARCHAR(20), product_name TEXT, category TEXT, subcategory TEXT,
 brand TEXT, price NUMERIC(14,2), cost_price NUMERIC(14,2),
 discount_range TEXT, rating_average NUMERIC(3,2), rating_count INTEGER,
 stock_quantity INTEGER, product_launch_date DATE, product_type TEXT,
 return_rate_baseline NUMERIC(8,4)
);

CREATE TABLE IF NOT EXISTS staging.orders (
 order_id VARCHAR(20), customer_id VARCHAR(20), order_date DATE, order_time TIME,
 order_status TEXT, shipping_method TEXT, delivery_city TEXT,
 delivery_state TEXT, coupon_code TEXT, discount_percentage NUMERIC(5,2),
 marketing_channel TEXT, subtotal NUMERIC(14,2), shipping_fee NUMERIC(14,2),
 tax_amount NUMERIC(14,2), final_amount NUMERIC(14,2), campaign_id VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS staging.order_items (
 order_item_id VARCHAR(30), order_id VARCHAR(30), product_id VARCHAR(30),
 quantity INTEGER, unit_price NUMERIC(14,2), discount_percentage NUMERIC(5,2),
 item_revenue NUMERIC(14,2), item_cost NUMERIC(14,2), profit NUMERIC(14,2)
);

CREATE TABLE IF NOT EXISTS staging.payments (
 payment_id VARCHAR(30), order_id VARCHAR(30), payment_date DATE,
 payment_method TEXT, payment_status TEXT, amount_paid NUMERIC(14,2),
 transaction_fee NUMERIC(14,2), refund_amount NUMERIC(14,2)
);

CREATE TABLE IF NOT EXISTS staging.shipments (
 shipment_id VARCHAR(30), order_id VARCHAR(30), warehouse_city TEXT,
 delivery_city TEXT, shipping_method TEXT, dispatch_date DATE,
 expected_delivery_date DATE, actual_delivery_date DATE,
 delivery_days NUMERIC(8,2), delivery_status TEXT, delayed_flag SMALLINT
);

CREATE TABLE IF NOT EXISTS staging.returns (
 return_id VARCHAR(30), order_id VARCHAR(30), customer_id VARCHAR(30),
 product_id VARCHAR(30), return_date DATE, return_reason TEXT,
 refund_amount NUMERIC(14,2), return_status TEXT
);

CREATE TABLE IF NOT EXISTS staging.customer_reviews (
 review_id VARCHAR(30), order_id VARCHAR(30), customer_id VARCHAR(30),
 product_id VARCHAR(30), review_date DATE, rating SMALLINT,
 review_sentiment TEXT, verified_purchase BOOLEAN
);

CREATE TABLE IF NOT EXISTS staging.marketing_campaigns (
 campaign_id VARCHAR(30), campaign_name TEXT, channel TEXT,
 campaign_start_date DATE, campaign_end_date DATE, campaign_type TEXT,
 target_segment TEXT, discount_percentage NUMERIC(5,2), conversions INTEGER,
 revenue_generated NUMERIC(16,2), impressions BIGINT, clicks BIGINT,
 campaign_cost NUMERIC(16,2), roi NUMERIC(10,3)
);

-- Basic landing-layer inventory
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM raw.customers
UNION ALL SELECT 'products', COUNT(*) FROM raw.products
UNION ALL SELECT 'orders', COUNT(*) FROM raw.orders
UNION ALL SELECT 'order_items', COUNT(*) FROM raw.order_items
UNION ALL SELECT 'payments', COUNT(*) FROM raw.payments
UNION ALL SELECT 'shipments', COUNT(*) FROM raw.shipments
UNION ALL SELECT 'returns', COUNT(*) FROM raw.returns
UNION ALL SELECT 'customer_reviews', COUNT(*) FROM raw.customer_reviews
UNION ALL SELECT 'marketing_campaigns', COUNT(*) FROM raw.marketing_campaigns
ORDER BY table_name;
