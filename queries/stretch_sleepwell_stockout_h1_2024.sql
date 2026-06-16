-- Sleepwell stockout investigation (Stretch): compare ordered vs shipped quantities by month and origin warehouse for H1 2024.
WITH sleepwell_products AS (
    SELECT product_id, sku, name
    FROM products
    WHERE product_line = 'Wellness'
      AND lower(name) LIKE 'sleepwell%'
),
sleepwell_lines AS (
    SELECT
        date_trunc('month', so.order_date) AS order_month,
        w.name AS origin_warehouse,
        sol.so_id,
        sol.sol_id,
        p.sku,
        p.name AS product_name,
        sol.qty_ordered,
        sol.qty_shipped,
        GREATEST(sol.qty_ordered - sol.qty_shipped, 0) AS qty_unfilled
    FROM sales_order_lines AS sol
    INNER JOIN sales_orders AS so
        ON so.so_id = sol.so_id
    INNER JOIN warehouses AS w
        ON w.warehouse_id = so.origin_warehouse_id
    INNER JOIN sleepwell_products AS p
        ON p.product_id = sol.product_id
    WHERE so.order_date >= DATE '2024-01-01'
      AND so.order_date < DATE '2024-07-01'
)
SELECT
    order_month,
    origin_warehouse,
    COUNT(DISTINCT so_id) AS sales_orders_with_sleepwell,
    COUNT(*) AS sleepwell_lines,
    SUM(qty_ordered) AS qty_ordered,
    SUM(qty_shipped) AS qty_shipped,
    SUM(qty_unfilled) AS qty_unfilled,
    ROUND(100.0 * SUM(qty_shipped) / NULLIF(SUM(qty_ordered), 0), 2) AS fill_rate_pct,
    COUNT(*) FILTER (WHERE qty_unfilled > 0) AS lines_with_short_ship,
    ROUND(100.0 * COUNT(*) FILTER (WHERE qty_unfilled > 0) / NULLIF(COUNT(*), 0), 2) AS short_ship_line_rate_pct
FROM sleepwell_lines
GROUP BY 1, 2
ORDER BY order_month, origin_warehouse;
