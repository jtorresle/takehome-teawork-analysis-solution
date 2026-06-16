-- Materialize the headline recall metrics used by the dashboard summary and KPI tiles.
WITH affected_vendor_lot AS (
    -- Resolve the recalled vendor lot from the known lot code.
    SELECT lot_id
    FROM lots
    WHERE vendor_lot_code = '002-22-069974'
),
affected_runs AS (
    -- Find every production run that consumed the recalled vendor lot.
    SELECT DISTINCT pi.run_id
    FROM production_inputs AS pi
    INNER JOIN affected_vendor_lot AS avl
        ON avl.lot_id = pi.lot_id
),
affected_finished_lots AS (
    -- Keep only the finished lots produced by those affected runs.
    SELECT po.lot_id
    FROM production_outputs AS po
    INNER JOIN affected_runs AS ar
        ON ar.run_id = po.run_id
),
affected_shipments AS (
    -- Translate affected finished lots into shipped orders, customers, and shipped units.
    SELECT
        so.customer_id,
        so.so_id,
        CAST(im.occurred_at AS DATE) AS shipped_date,
        im.qty AS affected_units_shipped
    FROM inventory_movements AS im
    INNER JOIN affected_finished_lots AS afl
        ON afl.lot_id = im.lot_id
    INNER JOIN sales_orders AS so
        ON so.so_id = im.so_id
    WHERE im.movement_type = 'ship'
)
SELECT
    COUNT(DISTINCT customer_id) AS total_customers_affected,
    COUNT(DISTINCT so_id) AS total_sales_orders_affected,
    SUM(affected_units_shipped) AS total_finished_units_affected,
    MIN(shipped_date) AS first_shipment_date,
    MAX(shipped_date) AS last_shipment_date
FROM affected_shipments
