---
title: Weekly Operations
---

```sql ops_kpis_data
select * from ops_kpis
```

```sql wholesale_late_rate_weekly_data
select * from wholesale_late_rate_weekly
```

```sql wholesale_open_backlog_data
select * from wholesale_open_backlog
```

```sql raw_material_cover_lowest_data
select * from raw_material_cover_lowest
```

This weekly view is built to catch the two issues the VP called out before they become escalations: wholesale orders slipping past a simple ship SLA, and raw materials drifting toward constrained cover. I define a wholesale order as late when it ships more than 2 days after order date, and I define material risk using current on-hand LP quantities versus trailing 90-day raw-material consumption, which makes the dashboard useful as an early warning rather than a postmortem.

<div class="grid grid-cols-1 md:grid-cols-4 gap-4">
  <BigValue data={ops_kpis_data} value="latest_week_late_rate_pct" title="Latest Week Late Rate %" />
  <BigValue data={ops_kpis_data} value="latest_week_late_orders" title="Latest Week Late Orders" />
  <BigValue data={ops_kpis_data} value="backlog_orders_4_plus_days" title="Open Wholesale Orders 4+ Days" />
  <BigValue data={ops_kpis_data} value="lowest_raw_material_cover_days" title="Lowest Raw Cover Days" />
</div>

## Weekly Late Rate

<LineChart
  data={wholesale_late_rate_weekly_data}
  x="ship_week"
  y="late_order_rate_pct"
  series="origin_warehouse"
  title="Late Wholesale Orders By Week"
/>

## Open Backlog

<BarChart
  data={wholesale_open_backlog_data}
  x="origin_warehouse"
  y="open_orders"
  series="age_bucket"
  type="stacked"
  title="Current Wholesale Backlog By Warehouse And Age"
/>

## Lowest Raw Cover

<BarChart
  data={raw_material_cover_lowest_data}
  x="material_name"
  y="days_of_cover"
  sort={false}
  title="10 Lowest Raw-Material Cover Days"
/>
