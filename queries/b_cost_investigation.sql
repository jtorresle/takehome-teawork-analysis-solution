-- Build the monthly raw-material cost series by supplier country using a received-quantity weighted average.
SELECT
    date_trunc('month', po.order_date) AS order_month,
    s.country AS origin_country,
    ROUND(
        SUM(pol.qty_received * pol.unit_cost) / NULLIF(SUM(pol.qty_received), 0),
        4
    ) AS weighted_avg_unit_cost,
    ROUND(SUM(pol.qty_received), 4) AS total_qty_received,
    COUNT(*) AS po_line_count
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
ORDER BY order_month, origin_country;
