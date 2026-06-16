-- Materialize the monthly shipment trend for all orders touched by the recalled lot.
WITH affected_vendor_lot AS (
    -- Resolve the recalled vendor lot first.
    SELECT lot_id
    FROM lots
    WHERE vendor_lot_code = '002-22-069974'
),
affected_runs AS (
    -- Find runs that consumed that recalled lot.
    SELECT DISTINCT pi.run_id
    FROM production_inputs AS pi
    INNER JOIN affected_vendor_lot AS avl
        ON avl.lot_id = pi.lot_id
),
affected_finished_lots AS (
    -- Reduce the scope to finished lots produced by affected runs.
    SELECT po.lot_id
    FROM production_outputs AS po
    INNER JOIN affected_runs AS ar
        ON ar.run_id = po.run_id
)
SELECT
    date_trunc('month', im.occurred_at) AS ship_month,
    COUNT(DISTINCT im.so_id) AS affected_orders,
    SUM(im.qty) AS affected_units
FROM inventory_movements AS im
INNER JOIN affected_finished_lots AS afl
    ON afl.lot_id = im.lot_id
WHERE im.movement_type = 'ship'
GROUP BY 1
ORDER BY 1
