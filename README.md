# Regional Sales & Marketing BI

An end-to-end analytics project combining **PostgreSQL 16** and **Power BI** for an Indian e-commerce business. It explores sales, customer behaviour, product profitability, campaign performance, delivery operations, payments, returns and customer reviews.

> **Dataset notice:** synthetic data generated for portfolio use. Findings describe this dataset, not a real company.

## Architecture

```text
Source CSVs → PostgreSQL 16
                 ├── raw       (source-shaped landing tables)
                 ├── staging   (typed and profiled tables)
                 └── analytics (dimensions, facts and reporting views)
                                      │
                                      ▼
                               Existing Power BI report
```

PostgreSQL is the reproducible data foundation; Power BI remains the semantic and presentation layer. The SQL views are intended to integrate with the existing report, not create a second dashboard.

## Report pages

| Page | Focus |
|---|---|
| Summary | Scope, definitions, takeaways and navigation |
| Executive Overview | Revenue, orders, AOV, profit, margin, high-ticket share, growth and geographic/category performance |
| Marketing & Customers | Campaign spend and attributed revenue, channel performance, acquisition and repeat customers |
| Operations & Experience | Delivery, returns, ratings, refunds and payment mix |

## Headline report metrics

Current report outputs include approximately **₹1.98bn delivered-order revenue**, **80.7K delivered orders**, **₹24.6K AOV**, **₹158.6M item profit**, **7.99% profit margin**, **1.93 campaign-attributed ROAS**, **78.3% repeat-customer rate**, **57.1% on-time delivery**, **10.4% delivered-order return rate** and **3.69 average rating**. Values depend on the report's measure definitions and filters.

## PostgreSQL data model

**Dimensions:** `dim_date`, `dim_customer`, `dim_product`, `dim_campaign`.

**Facts:** `fact_orders`, `fact_order_items`, `fact_payments`, `fact_shipments`, `fact_returns`, `fact_reviews`, `fact_marketing_campaigns`.

**Reporting views:** `vw_sales_performance`, `vw_product_performance`, `vw_customer_performance`, `vw_campaign_performance`, `vw_delivery_performance`, `vw_returns_performance`, `vw_payment_performance`, `vw_reviews_performance`.

| Entity | Rows | Grain |
|---|---:|---|
| Customers | 25,000 | One row per customer |
| Products | 550 | One row per product |
| Orders | 100,000 | One row per order |
| Order items | 254,331 | One row per order line |
| Payments | 100,000 | One row per unique payment |
| Shipments | 89,681 | One row per shipment |
| Returns | 12,075 | One row per return record |
| Reviews | 77,530 | One row per review |
| Campaigns | 151 | One row per campaign |

## Modelling and data-quality decisions

- Facts retain their own grains. Joining multiple one-to-many fact tables before aggregation can multiply revenue, payment, return and review values.
- Order-level `final_amount` includes shipping and tax; product-level `item_revenue` excludes them. These measures are intentionally distinct.
- Payment staging was loaded twice during the working session: 200,000 rows but 100,000 distinct IDs, with identical duplicate pairs. The analytics payment fact was deduplicated to 100,000 unique payment IDs using `DISTINCT ON`.
- The order-item fact was verified at 254,331 rows. The working SQL log contains repeated insert attempts; do not replay them against populated tables.
- Missing actual delivery dates are retained, not classified as on-time by default.
- Return records are retained even when the associated order status is not `Returned`; this is a source-data quirk.
- Payment refund totals and cases where refund exceeds payment are retained for investigation rather than silently corrected.
- Campaign impressions/clicks are estimated and campaign conversion/revenue metrics are derived or calibrated in this synthetic dataset. ROI/ROAS are descriptive and must not be interpreted as causal campaign lift.
- Source customer summary fields are not treated as the authoritative source for order-level KPIs.

## Repository structure

- `sql/` — PostgreSQL layer guide and read-only validation queries.
- `DAX/` — Power BI measures and calculated-column documentation, where present.
- `Report/` and `Screenshots/` — report artifacts, where present.

The PBIX uploaded during this session is not automatically committed to GitHub; it remains a separate local artifact unless explicitly added.

## Getting started

1. Create the project database in PostgreSQL 16.
2. Import the source CSVs into the `raw` tables.
3. Create and populate typed staging tables; run profiling and referential-integrity checks.
4. Create and populate analytics dimensions and fact tables.
5. Create the eight subject-area reporting views.
6. Connect/refresh the existing Power BI report against the PostgreSQL analytics layer and validate the measures.

See [SQL layer documentation](sql/README.md) for the schema map, grains, integration guidance and safe execution notes.

## Tools

PostgreSQL 16, pgAdmin 4, Power BI Desktop, DAX and Python/pandas for reconciliation.

## Author

Simran Tyagi
