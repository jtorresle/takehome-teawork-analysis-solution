-- Return the top 10 SKUs by shipped units in calendar year 2025.
SELECT
    p.sku,
    p.name AS product_name,
    p.product_line,
    SUM(sol.qty_shipped) AS units_shipped
FROM shipments AS s
INNER JOIN sales_orders AS so
    ON so.so_id = s.so_id
INNER JOIN sales_order_lines AS sol
    ON sol.so_id = so.so_id
INNER JOIN products AS p
    ON p.product_id = sol.product_id
WHERE so.status IN ('shipped', 'delivered')
  AND s.shipped_at >= DATE '2025-01-01'
  AND s.shipped_at < DATE '2026-01-01'
GROUP BY 1, 2, 3
ORDER BY units_shipped DESC, p.sku
LIMIT 10;
