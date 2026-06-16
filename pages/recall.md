---
title: Recall Impact — Darjeeling 2022
---

```sql recall_summary_data
select * from recall_summary
```

```sql recall_shipments_by_month_data
select * from recall_shipments_by_month
```

```sql recall_top_wholesale_accounts_data
select * from recall_top_wholesale_accounts
```

```sql recall_customers_by_state_data
select * from recall_customers_by_state
```

This recall traces vendor lot `002-22-069974` into downstream shipments that reached <Value data={recall_summary_data} column="total_customers_affected" /> customers across <Value data={recall_summary_data} column="total_sales_orders_affected" /> sales orders. Impacted shipments span from <Value data={recall_summary_data} column="first_shipment_date" /> through <Value data={recall_summary_data} column="last_shipment_date" />, with <Value data={recall_summary_data} column="total_finished_units_affected" /> finished units shipped. The concentration is strongest in the first shipment wave after production, but affected units continue appearing later as inventory works through the network.

<div class="grid grid-cols-1 md:grid-cols-3 gap-4">
  <BigValue data={recall_summary_data} value="total_customers_affected" title="Customers Affected" />
  <BigValue data={recall_summary_data} value="total_sales_orders_affected" title="Sales Orders Affected" />
  <BigValue data={recall_summary_data} value="total_finished_units_affected" title="Finished Units Affected" />
</div>

## Affected Shipments By Month

<LineChart
  data={recall_shipments_by_month_data}
  x="ship_month"
  y="affected_orders"
  title="Affected Sales Orders Shipped Per Month"
/>

## Top Wholesale Accounts

<DataTable data={recall_top_wholesale_accounts_data} />

## Geographic Distribution

<BarChart
  data={recall_customers_by_state_data}
  x="state"
  y="affected_customers"
  title="Affected Customers By State"
/>
