-- Score monthly raw-material costs against each country's trailing 12-month history.
WITH monthly_costs AS (
    -- Reuse the base monthly weighted-average cost series by origin country.
    SELECT
        date_trunc('month', po.order_date) AS order_month,
        s.country AS origin_country,
        SUM(pol.qty_received * pol.unit_cost) / NULLIF(SUM(pol.qty_received), 0) AS weighted_avg_unit_cost
    FROM purchase_order_lines AS pol
    INNER JOIN purchase_orders AS po
        ON po.po_id = pol.po_id
    INNER JOIN materials AS m
        ON m.material_id = pol.material_id
    INNER JOIN suppliers AS s
        ON s.supplier_id = po.supplier_id
    WHERE m.material_type = 'raw'
      AND po.order_date >= DATE '2018-01-01'
      AND pol.qty_received > 0
      AND pol.unit_cost IS NOT NULL
    GROUP BY 1, 2
),
scored AS (
    -- Compare each month to its own trailing 12-month baseline and volatility.
    SELECT
        order_month,
        origin_country,
        weighted_avg_unit_cost,
        AVG(weighted_avg_unit_cost) OVER (
            PARTITION BY origin_country
            ORDER BY order_month
            ROWS BETWEEN 12 PRECEDING AND 1 PRECEDING
        ) AS trailing_12m_avg,
        STDDEV_SAMP(weighted_avg_unit_cost) OVER (
            PARTITION BY origin_country
            ORDER BY order_month
            ROWS BETWEEN 12 PRECEDING AND 1 PRECEDING
        ) AS trailing_12m_stddev,
        COUNT(*) OVER (
            PARTITION BY origin_country
            ORDER BY order_month
            ROWS BETWEEN 12 PRECEDING AND 1 PRECEDING
        ) AS prior_months_available
    FROM monthly_costs
)
-- Keep only months with enough prior history and rank the largest deviations first.
SELECT
    order_month,
    origin_country,
    ROUND(weighted_avg_unit_cost, 4) AS weighted_avg_unit_cost,
    ROUND(trailing_12m_avg, 4) AS trailing_12m_avg,
    ROUND(weighted_avg_unit_cost - trailing_12m_avg, 4) AS absolute_deviation,
    ROUND(
        100.0 * (weighted_avg_unit_cost - trailing_12m_avg) / NULLIF(trailing_12m_avg, 0),
        2
    ) AS pct_deviation,
    ROUND(
        (weighted_avg_unit_cost - trailing_12m_avg) / NULLIF(trailing_12m_stddev, 0),
        2
    ) AS z_score
FROM scored
WHERE prior_months_available >= 6
ORDER BY ABS(pct_deviation) DESC, ABS(z_score) DESC, order_month;
