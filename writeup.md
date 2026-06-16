# TL;DR

I completed Parts A-D and built both Evidence dashboards. Key signals: Sri Lanka raw-material cost spike (2022) and a Darjeeling vendor-lot recall reaching thousands of customers.

# Key findings

- Part C: Vendor lot `002-22-069974` is `lot_id = 69974` (`Darjeeling Second Flush — Standard Grade`), received `2022-09-05`.
- Part C: That lot feeds 9 runs → 9 finished lots → 2,688 customers / 18,676 shipped units. Affected shipments span `2022-09-07` to `2024-08-23`.

Part B: Sri Lanka is the standout anomaly. From Jun-Oct 2022, monthly weighted-average raw-material unit cost jumped well above its trailing 12-month baseline, peaking at 31.9/unit in Oct 2022 (+46% to +54% vs trailing baseline). I flagged anomalies via trailing 12-month mean/stddev (z-score) by country-month; caveat: PO order month + trailing baseline is a screening definition, so I'd validate receipt timing and mix before attributing to pricing.

| Month | Weighted avg unit cost | Trailing 12m avg | Pct deviation |
|---|---:|---:|---:|
| 2022-09 | 31.76 | 20.62 | 54.04% |
| 2022-10 | 31.87 | 21.78 | 46.35% |

![](./charts/Heatmap_z-score.png)

![](./charts/raw_material_cost_vs_movil_average_Sri_Lanka.png)



# Assumptions and caveats

- Part B: bucketed by PO order month and weighted by `qty_received` because there is no `purchase_order_line -> lot receipt` FK; I'd confirm receipt-month timing, units, and mix effects.
- Part C/D1: used `inventory_movements` ship rows for lot-to-order linkage; I'd validate `so_id` population, returns/adjustments, and ship-movement dedupe.
- Part D2: defined late as `order_date -> shipped_at > 2 days` and backlog as `picking/packed`; I'd align the SLA definition and status semantics.

# Data quality notes

- The 2022 vendor lot appears again in a Feb 2026 production run; I'd confirm shelf-life and lineage rules.
- Raw-material cover from `lp_contents` vs trailing 90-day usage is extremely high; I'd validate unit conventions.

# What I'd do with more time

I would add a reproducible export pipeline for CSVs and build a receipt-month procurement mart, and use some ML model to predict future raw material needs.

# How I used AI

AI helped scaffold SQL and Evidence pages; I corrected it in the D1 section for orders, the so.status_order filter, when initially created, only filtered for orders with a delivered status, but since it was joined with the shipped table, the idea was to see all the records of those orders that had already been shipped or delivered.

# If I were going to materialize one mart table for the analytics team based on what I learned in this exercise, I would build:

`mart_lot_order_fulfillment`: one row per shipped sales-order line × finished lot to standardize recall scope and lot-level revenue exposure.

# Stretch (optional): Sleepwell stockout investigation

Sleepwell short-ships cluster in Mar 2024. Fill rate drops to 85.4% (Eastern PA DC) and 88.0% (Portland), then returns to ~99% by May-Jun 2024, suggesting a temporary constraint.
