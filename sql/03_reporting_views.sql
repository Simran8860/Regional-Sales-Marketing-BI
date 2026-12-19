-- Regional Sales & Marketing BI
-- PostgreSQL 16 | Reporting views consumed by the existing Power BI model.
-- Keep each view at its declared subject-area grain. Do not join these views
-- together indiscriminately: several represent independent one-to-many facts.

CREATE OR REPLACE VIEW analytics.vw_sales_performance AS
SELECT
    fo.order_id,
    dd.full_date AS order_date,
    dd.year_number,
    dd.quarter_number,
    dd.month_number,
    dd.month_name,
    dc.customer_id,
    dc.gender,
    dc.age_group,
    dc.state AS customer_state,
    dc.city AS customer_city,
    dc.customer_segment,
    dcam.campaign_id,
    dcam.campaign_name,
    dcam.channel AS campaign_channel,
    fo.order_status,
    fo.shipping_method,
    fo.delivery_state,
    fo.marketing_channel,
    fo.coupon_code,
    fo.discount_percentage,
    fo.subtotal,
    fo.shipping_fee,
    fo.tax_amount,
    fo.final_amount
FROM analytics.fact_orders fo
JOIN analytics.dim_customer dc ON fo.customer_key = dc.customer_key
JOIN analytics.dim_date dd ON fo.order_date_key = dd.date_key
LEFT JOIN analytics.dim_campaign dcam ON fo.campaign_key = dcam.campaign_key;

CREATE OR REPLACE VIEW analytics.vw_product_performance AS
SELECT
    foi.order_item_id,
    foi.order_id,
    dd.full_date AS order_date,
    dd.year_number,
    dd.month_number,
    dd.month_name,
    dp.product_id,
    dp.product_name,
    dp.category,
    dp.subcategory,
    dp.brand,
    dp.product_type,
    dc.state AS customer_state,
    dc.customer_segment,
    foi.quantity,
    foi.unit_price,
    foi.discount_percentage,
    foi.item_revenue,
    foi.item_cost,
    foi.profit
FROM analytics.fact_order_items foi
JOIN analytics.dim_product dp ON foi.product_key = dp.product_key
JOIN analytics.dim_date dd ON foi.order_date_key = dd.date_key
JOIN analytics.dim_customer dc ON foi.customer_key = dc.customer_key;

CREATE OR REPLACE VIEW analytics.vw_customer_performance AS
SELECT
    dc.customer_id,
    dc.gender,
    dc.age,
    dc.age_group,
    dc.state,
    dc.city,
    dc.customer_segment,
    dc.preferred_device,
    dc.acquisition_channel,
    dc.customer_status,
    dc.loyalty_tier,
    COUNT(DISTINCT fo.order_id) AS total_orders,
    COUNT(DISTINCT fo.order_id) FILTER (WHERE fo.order_status = 'Delivered') AS delivered_orders,
    ROUND(SUM(fo.final_amount), 2) AS total_order_value,
    ROUND(AVG(fo.final_amount), 2) AS average_order_value,
    MIN(dd.full_date) AS first_order_date,
    MAX(dd.full_date) AS latest_order_date
FROM analytics.dim_customer dc
LEFT JOIN analytics.fact_orders fo ON dc.customer_key = fo.customer_key
LEFT JOIN analytics.dim_date dd ON fo.order_date_key = dd.date_key
GROUP BY
    dc.customer_key, dc.customer_id, dc.gender, dc.age, dc.age_group,
    dc.state, dc.city, dc.customer_segment, dc.preferred_device,
    dc.acquisition_channel, dc.customer_status, dc.loyalty_tier;

CREATE OR REPLACE VIEW analytics.vw_campaign_performance AS
SELECT
    dc.campaign_id,
    dc.campaign_name,
    dc.channel,
    dc.campaign_type,
    dc.target_segment,
    dc.campaign_start_date,
    dc.campaign_end_date,
    dc.discount_percentage,
    fc.conversions,
    fc.revenue_generated,
    fc.impressions,
    fc.clicks,
    fc.campaign_cost,
    fc.roi,
    ROUND(100.0 * fc.clicks / NULLIF(fc.impressions, 0), 2) AS click_through_rate_pct,
    ROUND(100.0 * fc.conversions / NULLIF(fc.clicks, 0), 2) AS conversion_rate_pct
FROM analytics.fact_marketing_campaigns fc
JOIN analytics.dim_campaign dc ON fc.campaign_key = dc.campaign_key;

CREATE OR REPLACE VIEW analytics.vw_delivery_performance AS
SELECT
    fs.shipment_id,
    fs.order_id,
    dd.full_date AS order_date,
    fs.dispatch_date,
    fs.expected_delivery_date,
    fs.actual_delivery_date,
    fs.warehouse_city,
    fs.delivery_city,
    fs.shipping_method,
    fs.delivery_days,
    fs.delivery_status,
    fs.delayed_flag,
    fo.order_status,
    fo.final_amount,
    fo.delivery_state
FROM analytics.fact_shipments fs
JOIN analytics.fact_orders fo ON fs.order_id = fo.order_id
JOIN analytics.dim_date dd ON fs.order_date_key = dd.date_key;

CREATE OR REPLACE VIEW analytics.vw_returns_performance AS
SELECT
    fr.return_id,
    fr.order_id,
    fr.return_date,
    fr.return_reason,
    fr.return_status,
    fr.refund_amount,
    dc.customer_id,
    dc.state AS customer_state,
    dc.customer_segment,
    dp.product_id,
    dp.product_name,
    dp.category,
    dp.subcategory,
    dp.brand,
    fo.order_status,
    fo.final_amount AS original_order_amount
FROM analytics.fact_returns fr
JOIN analytics.dim_customer dc ON fr.customer_key = dc.customer_key
JOIN analytics.dim_product dp ON fr.product_key = dp.product_key
JOIN analytics.fact_orders fo ON fr.order_id = fo.order_id;

CREATE OR REPLACE VIEW analytics.vw_payment_performance AS
SELECT
    fp.payment_id,
    fp.order_id,
    dd.full_date AS order_date,
    fp.payment_date,
    dc.customer_id,
    dc.state AS customer_state,
    dc.customer_segment,
    fp.payment_method,
    fp.payment_status,
    fp.amount_paid,
    fp.transaction_fee,
    fp.refund_amount,
    fo.order_status
FROM analytics.fact_payments fp
JOIN analytics.fact_orders fo ON fp.order_id = fo.order_id
JOIN analytics.dim_customer dc ON fo.customer_key = dc.customer_key
JOIN analytics.dim_date dd ON fp.order_date_key = dd.date_key;

CREATE OR REPLACE VIEW analytics.vw_reviews_performance AS
SELECT
    fr.review_id,
    fr.order_id,
    fr.review_date,
    dc.customer_id,
    dc.state AS customer_state,
    dc.customer_segment,
    dp.product_id,
    dp.product_name,
    dp.category,
    dp.subcategory,
    dp.brand,
    fr.rating,
    fr.review_sentiment,
    fr.verified_purchase
FROM analytics.fact_reviews fr
JOIN analytics.dim_customer dc ON fr.customer_key = dc.customer_key
JOIN analytics.dim_product dp ON fr.product_key = dp.product_key;

-- View inventory check
SELECT table_name
FROM information_schema.views
WHERE table_schema = 'analytics'
ORDER BY table_name;
