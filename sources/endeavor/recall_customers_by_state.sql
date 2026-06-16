-- Materialize the geographic footprint of customers affected by the recalled lot.
WITH affected_vendor_lot AS (
    -- Resolve the recalled vendor lot from its vendor lot code.
    SELECT lot_id
    FROM lots
    WHERE vendor_lot_code = '002-22-069974'
),
affected_runs AS (
    -- Find runs where that lot was consumed.
    SELECT DISTINCT pi.run_id
    FROM production_inputs AS pi
    INNER JOIN affected_vendor_lot AS avl
        ON avl.lot_id = pi.lot_id
),
affected_finished_lots AS (
    -- Keep only the finished lots produced by affected runs.
    SELECT po.lot_id
    FROM production_outputs AS po
    INNER JOIN affected_runs AS ar
        ON ar.run_id = po.run_id
)
SELECT
    COALESCE(so.ship_state, c.state, 'Unknown') AS state,
    COUNT(DISTINCT c.customer_id) AS affected_customers,
    COUNT(DISTINCT so.so_id) AS affected_orders
FROM inventory_movements AS im
INNER JOIN affected_finished_lots AS afl
    ON afl.lot_id = im.lot_id
INNER JOIN sales_orders AS so
    ON so.so_id = im.so_id
INNER JOIN customers AS c
    ON c.customer_id = so.customer_id
WHERE im.movement_type = 'ship'
GROUP BY 1
ORDER BY affected_customers DESC, state
LIMIT 15
