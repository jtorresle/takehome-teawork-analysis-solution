-- Confirm the recalled vendor lot and show the raw material tied to that lot code.
SELECT
    l.lot_id,
    l.vendor_lot_code,
    l.material_id,
    m.name AS material_name,
    l.received_at
FROM lots AS l
INNER JOIN materials AS m
    ON m.material_id = l.material_id
WHERE l.vendor_lot_code = '002-22-069974';
