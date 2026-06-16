-- Return monthly DTC revenue for the last 24 full months in the dataset.
WITH max_shipment_month AS (
    -- Find the latest shipped month for valid DTC orders so the current partial month is excluded.
    SELECT date_trunc('month', max(s.shipped_at)) AS current_data_month
    FROM shipments AS s
    INNER JOIN sales_orders AS so
        ON so.so_id = s.so_id
    WHERE so.channel = 'dtc'
      AND so.status IN ('shipped', 'delivered')
      AND s.shipped_at IS NOT NULL
),
monthly_dtc_revenue AS (
    -- Aggregate shipped revenue by shipment month using actual shipped quantity and actual charged price.
    SELECT
        date_trunc('month', s.shipped_at) AS revenue_month,
        SUM(sol.qty_shipped * sol.unit_price) AS dtc_revenue
    FROM sales_orders AS so
    INNER JOIN sales_order_lines AS sol
        ON sol.so_id = so.so_id
    INNER JOIN shipments AS s
        ON s.so_id = so.so_id
    CROSS JOIN max_shipment_month AS msm
    WHERE so.channel = 'dtc'
      AND so.status IN ('shipped', 'delivered')
      AND s.shipped_at >= msm.current_data_month - INTERVAL '24 months'
      AND s.shipped_at < msm.current_data_month
    GROUP BY 1
)
SELECT
    revenue_month,
    ROUND(dtc_revenue, 2) AS dtc_revenue
FROM monthly_dtc_revenue
ORDER BY revenue_month;
