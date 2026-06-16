-- Find every production run that consumed the recalled vendor lot.
WITH affected_vendor_lot AS (
    -- Resolve the lot_id once so the rest of the query reads more clearly.
    SELECT lot_id
    FROM lots
    WHERE vendor_lot_code = '002-22-069974'
)
SELECT
    pr.run_id,
    pr.target_product_id,
    p.name AS target_product_name,
    pr.started_at,
    pr.completed_at,
    pr.actual_qty
FROM production_inputs AS pi
INNER JOIN affected_vendor_lot AS avl
    ON avl.lot_id = pi.lot_id
INNER JOIN production_runs AS pr
    ON pr.run_id = pi.run_id
INNER JOIN products AS p
    ON p.product_id = pr.target_product_id
ORDER BY pr.started_at, pr.run_id;
