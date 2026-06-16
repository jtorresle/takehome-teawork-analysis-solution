-- Materialize the top wholesale accounts affected by the recalled lot, ranked by shipped units.
WITH affected_vendor_lot AS (
    -- Resolve the recalled vendor lot once for reuse downstream.
    SELECT lot_id
    FROM lots
    WHERE vendor_lot_code = '002-22-069974'
),
affected_runs AS (
    -- Pull runs that consumed that vendor lot.
    SELECT DISTINCT pi.run_id
    FROM production_inputs AS pi
    INNER JOIN affected_vendor_lot AS avl
        ON avl.lot_id = pi.lot_id
),
affected_finished_lots AS (
    -- Keep the finished lots created by those affected runs.
    SELECT po.lot_id
    FROM production_outputs AS po
    INNER JOIN affected_runs AS ar
        ON ar.run_id = po.run_id
)
SELECT
    COALESCE(parent.name, c.name) AS account_name,
    c.channel,
    COUNT(DISTINCT so.so_id) AS affected_orders,
    SUM(im.qty) AS affected_units
FROM inventory_movements AS im
INNER JOIN affected_finished_lots AS afl
    ON afl.lot_id = im.lot_id
INNER JOIN sales_orders AS so
    ON so.so_id = im.so_id
INNER JOIN customers AS c
    ON c.customer_id = so.customer_id
LEFT JOIN customers AS parent
    ON parent.customer_id = c.parent_customer_id
WHERE im.movement_type = 'ship'
  AND c.channel IN ('wholesale_retail', 'wholesale_cafe', 'foodservice')
GROUP BY 1, 2
ORDER BY affected_units DESC, account_name
LIMIT 10
