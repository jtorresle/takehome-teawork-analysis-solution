-- Materialize the 10 raw materials with the lowest estimated days of cover.
WITH on_hand AS (
    -- Approximate current on-hand raw inventory from vendor lots on license plates.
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
    -- Estimate demand using the last 90 days of production consumption.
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
    m.name AS material_name,
    COALESCE(m.origin, 'Blended ingredient') AS origin,
    ROUND(COALESCE(oh.qty_on_hand, 0), 1) AS qty_on_hand,
    ROUND(ru.avg_daily_qty_consumed, 2) AS avg_daily_usage,
    ROUND(COALESCE(oh.qty_on_hand, 0) / NULLIF(ru.avg_daily_qty_consumed, 0), 1) AS days_of_cover
FROM materials AS m
INNER JOIN recent_usage AS ru
    ON ru.material_id = m.material_id
LEFT JOIN on_hand AS oh
    ON oh.material_id = m.material_id
WHERE m.material_type = 'raw'
ORDER BY days_of_cover ASC
LIMIT 10
