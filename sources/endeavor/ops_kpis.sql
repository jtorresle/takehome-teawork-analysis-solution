-- Materialize the four KPI values shown at the top of the weekly operations dashboard.
WITH latest_wholesale_week AS (
    -- Anchor the KPI view to the most recent wholesale shipment week in the dataset.
    SELECT date_trunc('week', max(s.shipped_at)) AS latest_ship_week
    FROM sales_orders AS so
    INNER JOIN shipments AS s
        ON s.so_id = so.so_id
    WHERE so.channel IN ('wholesale_retail', 'wholesale_cafe', 'foodservice')
      AND s.shipped_at IS NOT NULL
),
latest_week_orders AS (
    -- Measure ship lag for delivered wholesale orders in that latest shipment week.
    SELECT
        date_diff('day', so.order_date, CAST(s.shipped_at AS DATE)) AS days_to_ship
    FROM sales_orders AS so
    INNER JOIN shipments AS s
        ON s.so_id = so.so_id
    CROSS JOIN latest_wholesale_week AS lww
    WHERE so.channel IN ('wholesale_retail', 'wholesale_cafe', 'foodservice')
      AND so.status IN ('delivered','shipped')
      AND date_trunc('week', s.shipped_at) = lww.latest_ship_week
),
open_wholesale_orders AS (
    -- Bucket currently open wholesale orders by age so the dashboard can flag stale backlog.
    SELECT
        CASE
            WHEN date_diff('day', so.order_date, anchor.max_order_date) <= 1 THEN '0-1 days'
            WHEN date_diff('day', so.order_date, anchor.max_order_date) <= 3 THEN '2-3 days'
            ELSE '4+ days'
        END AS age_bucket
    FROM sales_orders AS so
    CROSS JOIN (
        SELECT max(order_date) AS max_order_date
        FROM sales_orders
    ) AS anchor
    WHERE so.channel IN ('wholesale_retail', 'wholesale_cafe', 'foodservice')
      AND so.status IN ('picking', 'packed')
),
raw_material_cover AS (
    -- Estimate raw-material cover using current on-hand quantity and trailing 90-day usage.
    WITH on_hand AS (
        -- Approximate on-hand raw inventory from vendor lots currently present on license plates.
        SELECT
            l.material_id,
            SUM(lpc.qty) AS qty_on_hand
        FROM lp_contents AS lpc
        INNER JOIN lots AS l
            ON l.lot_id = lpc.lot_id
        INNER JOIN materials AS m
            ON m.material_id = l.material_id
        WHERE l.lot_source = 'vendor'
          AND m.material_type = 'raw'
        GROUP BY 1
    ),
    recent_usage AS (
        -- Use the last 90 days of production consumption as the demand-rate baseline.
        SELECT
            pi.material_id,
            SUM(pi.qty_consumed) / 90.0 AS avg_daily_qty_consumed
        FROM production_inputs AS pi
        INNER JOIN production_runs AS pr
            ON pr.run_id = pi.run_id
        WHERE pr.started_at >= (
            SELECT max(started_at) - INTERVAL '90 days'
            FROM production_runs
        )
        GROUP BY 1
    )
    SELECT
        COALESCE(oh.qty_on_hand, 0) / NULLIF(ru.avg_daily_qty_consumed, 0) AS days_of_cover
    FROM materials AS m
    INNER JOIN recent_usage AS ru
        ON ru.material_id = m.material_id
    LEFT JOIN on_hand AS oh
        ON oh.material_id = m.material_id
    WHERE m.material_type = 'raw'
)
SELECT
    ROUND(100.0 * AVG(CASE WHEN days_to_ship > 2 THEN 1 ELSE 0 END), 2) AS latest_week_late_rate_pct,
    COUNT(*) FILTER (WHERE days_to_ship > 2) AS latest_week_late_orders,
    (SELECT COUNT(*) FROM open_wholesale_orders WHERE age_bucket = '4+ days') AS backlog_orders_4_plus_days,
    (SELECT ROUND(MIN(days_of_cover), 1) FROM raw_material_cover) AS lowest_raw_material_cover_days
FROM latest_week_orders
