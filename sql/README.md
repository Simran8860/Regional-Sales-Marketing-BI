# PostgreSQL layer

This folder documents the PostgreSQL 16 implementation behind the existing Power BI report.

## Layer design

| Schema | Responsibility | Main objects |
|---|---|---|
| `raw` | Landing layer; source columns retained as text | customers, products, orders, order_items, payments, shipments, returns, customer_reviews, marketing_campaigns |
| `staging` | Typed, profiled source tables | Same nine entities using DATE, TIME, BOOLEAN, INTEGER and NUMERIC types |
| `analytics` | Reporting model | Four dimensions, seven fact tables and eight subject-area views |

## Analytics model

**Dimensions**
- `dim_date` — 2023-01-01 to 2025-12-31 (1,096 dates).
- `dim_customer` — one row per customer (25,000).
- `dim_product` — one row per product (550).
- `dim_campaign` — one row per campaign (151).

**Facts and grain**
- `fact_orders` — one row per order (100,000).
- `fact_order_items` — one row per order line (254,331).
- `fact_payments` — one row per unique payment ID (100,000).
- `fact_shipments` — one row per shipment (89,681).
- `fact_returns` — one row per return record (12,075).
- `fact_reviews` — one row per review (77,530).
- `fact_marketing_campaigns` — one row per campaign (151).

## Power BI integration

Use these views as subject-area sources for the existing report:
`vw_sales_performance`, `vw_product_performance`, `vw_customer_performance`, `vw_campaign_performance`, `vw_delivery_performance`, `vw_returns_performance`, `vw_payment_performance` and `vw_reviews_performance`.

This is one integrated project: PostgreSQL supplies the structured analytics layer, while the existing PBIX retains its DAX measures, KPI tiles, visuals, slicers and report pages.

## Safe execution notes

The uploaded SQL files were working files from the database build. The second file includes repeated statements and troubleshooting attempts; they are an execution record, **not one idempotent script to replay from top to bottom**.

1. Payment staging was inserted twice. Its 200,000 rows represented 100,000 payment IDs, each duplicated identically. The analytics fact load used `DISTINCT ON (payment_id)` to retain one row per payment.
2. The order-item fact insert appears twice in the working log. The populated table was verified at 254,331 rows. Do not rerun either insert on the existing database.
3. Staging shipment `delayed_flag` is SMALLINT (0/1); analytics stores it as BOOLEAN using a CASE expression.
4. Keep order-level `final_amount` (includes shipping/tax) distinct from item-level `item_revenue` (product-level revenue).
5. Do not join several one-to-many fact tables into one wide table before aggregation.
6. Retain all return rows, including rows whose order status is not Returned.
7. Campaign impressions/clicks and campaign outcomes are synthetic/estimated/calibrated. Treat campaign ROI/ROAS as descriptive, not causal.

## Refresh sequence

For a clean rebuild: create raw tables and import CSVs → create/populate staging → run quality and referential checks → create/populate dimensions → create/populate facts → create reporting views → refresh Power BI.

For the existing database, rerun only a targeted `CREATE OR REPLACE VIEW` or read-only validation query. Check row counts before any INSERT.
