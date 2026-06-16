-- Materialize the weekly late-shipment trend for wholesale orders by origin warehouse.
SELECT
    date_trunc('week', CAST(s.shipped_at AS DATE)) AS ship_week,
    w.name AS origin_warehouse,
    COUNT(*) AS orders_shipped,
    COUNT(*) FILTER (
        WHERE date_diff('day', so.order_date, CAST(s.shipped_at AS DATE)) > 2
    ) AS late_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE date_diff('day', so.order_date, CAST(s.shipped_at AS DATE)) > 2
        ) / COUNT(*),
        2
    ) AS late_order_rate_pct
FROM sales_orders AS so
INNER JOIN shipments AS s
    ON s.so_id = so.so_id
INNER JOIN warehouses AS w
    ON w.warehouse_id = so.origin_warehouse_id
WHERE so.channel IN ('wholesale_retail', 'wholesale_cafe', 'foodservice')
  AND so.status IN ('delivered','shipped') 
  AND s.shipped_at >= (
      SELECT max(shipped_at) - INTERVAL '16 weeks'
      FROM shipments
  )
GROUP BY 1, 2
ORDER BY 1, 2
