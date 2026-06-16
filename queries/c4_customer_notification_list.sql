-- Build the recall notification list by tracing the recalled vendor lot to shipped sales orders.
WITH affected_vendor_lot AS (
    -- Start from the known vendor lot code.
    SELECT lot_id
    FROM lots
    WHERE vendor_lot_code = '002-22-069974'
),
affected_runs AS (
    -- Identify all runs that consumed the recalled lot.
    SELECT DISTINCT pi.run_id
    FROM production_inputs AS pi
    INNER JOIN affected_vendor_lot AS avl
        ON avl.lot_id = pi.lot_id
),
affected_finished_lots AS (
    -- Reduce the scope to only finished lots created by those affected runs.
    SELECT po.lot_id
    FROM production_outputs AS po
    INNER JOIN affected_runs AS ar
        ON ar.run_id = po.run_id
)
SELECT
    c.customer_id,
    c.name AS customer_name,
    c.channel,
    COALESCE(so.ship_state, c.state) AS state,
    so.so_id,
    im.occurred_at AS shipped_at
FROM inventory_movements AS im
INNER JOIN affected_finished_lots AS afl
    ON afl.lot_id = im.lot_id
INNER JOIN sales_orders AS so
    ON so.so_id = im.so_id
INNER JOIN customers AS c
    ON c.customer_id = so.customer_id
WHERE im.movement_type = 'ship'
ORDER BY shipped_at, so.so_id;
