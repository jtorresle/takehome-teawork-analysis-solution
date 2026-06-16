-- Materialize the current open wholesale backlog by warehouse and age bucket.
WITH anchor AS (
    -- Use the latest order date in the dataset as the reference point for backlog age.
    SELECT max(order_date) AS max_order_date
    FROM sales_orders
)
SELECT
    w.name AS origin_warehouse,
    CASE
        WHEN date_diff('day', so.order_date, anchor.max_order_date) <= 1 THEN '0-1 days'
        WHEN date_diff('day', so.order_date, anchor.max_order_date) <= 3 THEN '2-3 days'
        ELSE '4+ days'
    END AS age_bucket,
    COUNT(*) AS open_orders
FROM sales_orders AS so
INNER JOIN warehouses AS w
    ON w.warehouse_id = so.origin_warehouse_id
CROSS JOIN anchor
WHERE so.channel IN ('wholesale_retail', 'wholesale_cafe', 'foodservice')
  AND so.status IN ('picking', 'packed')
GROUP BY 1, 2
ORDER BY 1, 2
