-- List the finished-product lots produced by runs that consumed the recalled vendor lot.
WITH affected_vendor_lot AS (
    -- Resolve the recalled vendor lot first.
    SELECT lot_id
    FROM lots
    WHERE vendor_lot_code = '002-22-069974'
),
affected_runs AS (
    -- A single lot can feed multiple runs, so deduplicate run_ids before joining outputs.
    SELECT DISTINCT pi.run_id
    FROM production_inputs AS pi
    INNER JOIN affected_vendor_lot AS avl
        ON avl.lot_id = pi.lot_id
)
SELECT
    po.lot_id,
    po.product_id,
    p.name AS product_name,
    po.qty_produced
FROM production_outputs AS po
INNER JOIN affected_runs AS ar
    ON ar.run_id = po.run_id
INNER JOIN products AS p
    ON p.product_id = po.product_id
ORDER BY po.lot_id;
