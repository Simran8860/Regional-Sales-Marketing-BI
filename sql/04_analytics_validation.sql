-- Regional Sales & Marketing BI | PostgreSQL 16
-- Read-only reconciliation checks. Run after analytics tables are populated.

-- 1. Analytics object row counts
SELECT 'dim_date' AS object_name, COUNT(*) AS row_count FROM analytics.dim_date
UNION ALL SELECT 'dim_customer', COUNT(*) FROM analytics.dim_customer
UNION ALL SELECT 'dim_product', COUNT(*) FROM analytics.dim_product
UNION ALL SELECT 'dim_campaign', COUNT(*) FROM analytics.dim_campaign
UNION ALL SELECT 'fact_orders', COUNT(*) FROM analytics.fact_orders
UNION ALL SELECT 'fact_order_items', COUNT(*) FROM analytics.fact_order_items
UNION ALL SELECT 'fact_payments', COUNT(*) FROM analytics.fact_payments
UNION ALL SELECT 'fact_shipments', COUNT(*) FROM analytics.fact_shipments
UNION ALL SELECT 'fact_returns', COUNT(*) FROM analytics.fact_returns
UNION ALL SELECT 'fact_reviews', COUNT(*) FROM analytics.fact_reviews
UNION ALL SELECT 'fact_marketing_campaigns', COUNT(*) FROM analytics.fact_marketing_campaigns
ORDER BY object_name;

-- 2. Fact grain / uniqueness
SELECT COUNT(*) AS rows, COUNT(DISTINCT order_id) AS unique_order_ids
FROM analytics.fact_orders;

SELECT COUNT(*) AS rows, COUNT(DISTINCT order_item_id) AS unique_order_item_ids
FROM analytics.fact_order_items;

SELECT COUNT(*) AS rows, COUNT(DISTINCT payment_id) AS unique_payment_ids
FROM analytics.fact_payments;

-- 3. Delivered-order KPIs (order grain)
SELECT
    COUNT(*) FILTER (WHERE order_status = 'Delivered') AS delivered_orders,
    ROUND(SUM(final_amount) FILTER (WHERE order_status = 'Delivered'), 2)
        AS delivered_order_value_including_shipping_tax
FROM analytics.fact_orders;

-- 4. Product KPIs (order-line grain)
SELECT
    COUNT(*) AS order_lines,
    SUM(quantity) AS units_sold,
    ROUND(SUM(item_revenue), 2) AS item_revenue_excluding_shipping_tax,
    ROUND(SUM(profit), 2) AS item_profit
FROM analytics.fact_order_items;

-- 5. Shipment completeness and delay flags
SELECT
    COUNT(*) AS shipments,
    COUNT(*) FILTER (WHERE delayed_flag IS TRUE) AS delayed_shipments,
    COUNT(*) FILTER (WHERE actual_delivery_date IS NULL) AS missing_actual_delivery_dates,
    ROUND(AVG(delivery_days), 2) AS average_delivery_days
FROM analytics.fact_shipments;

-- 6. Return records retained independently of order status
SELECT
    COUNT(*) AS return_records,
    COUNT(DISTINCT order_id) AS distinct_orders_with_return_records,
    COUNT(*) FILTER (WHERE refund_amount = 0) AS zero_refund_records,
    ROUND(SUM(refund_amount), 2) AS total_return_record_refunds
FROM analytics.fact_returns;

-- 7. Review quality
SELECT
    COUNT(*) AS reviews,
    COUNT(DISTINCT review_id) AS unique_reviews,
    ROUND(AVG(rating), 2) AS average_rating,
    COUNT(*) FILTER (WHERE review_sentiment IS NULL) AS missing_sentiments
FROM analytics.fact_reviews;

-- 8. Campaign totals (synthetic/derived; descriptive, not causal)
SELECT
    COUNT(*) AS campaigns,
    SUM(conversions) AS conversions,
    SUM(impressions) AS impressions,
    SUM(clicks) AS clicks,
    ROUND(SUM(revenue_generated), 2) AS campaign_attributed_revenue,
    ROUND(SUM(campaign_cost), 2) AS campaign_cost,
    ROUND(AVG(roi), 3) AS unweighted_average_campaign_roi
FROM analytics.fact_marketing_campaigns;

-- 9. Payment status and refund review
SELECT
    payment_status,
    COUNT(*) AS payments,
    ROUND(SUM(amount_paid), 2) AS amount_paid,
    ROUND(SUM(refund_amount), 2) AS refunds,
    COUNT(*) FILTER (WHERE refund_amount > amount_paid) AS refund_exceeds_payment_count
FROM analytics.fact_payments
GROUP BY payment_status
ORDER BY payments DESC;
