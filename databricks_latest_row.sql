-- Databricks SQL: keep only the latest row per order
-- Uses a temporary view, so no table is created in your catalog.
 
-- The source adds a new row for every change.
CREATE OR REPLACE TEMPORARY VIEW order_events AS
SELECT * FROM VALUES
    (1, 1042, 'placed',    TIMESTAMP '2026-12-01 09:00:00'),
    (2, 1043, 'placed',    TIMESTAMP '2026-12-01 10:30:00'),
    (3, 1042, 'shipped',   TIMESTAMP '2026-12-02 14:00:00'),
    (4, 1044, 'placed',    TIMESTAMP '2026-12-03 08:15:00'),
    (5, 1043, 'shipped',   TIMESTAMP '2026-12-03 16:45:00'),
    (6, 1042, 'delivered', TIMESTAMP '2026-12-04 11:20:00')
AS t(event_id, order_id, status, updated_at);
 
-- The problem: counting rows gives 6, but there are only 3 orders.
SELECT COUNT(*)                 AS total_rows,
       COUNT(DISTINCT order_id) AS total_orders
FROM order_events;
 
-- The fix: QUALIFY filters on the window function directly, no CTE needed.
-- event_id breaks ties when two changes share the same timestamp.
SELECT order_id, status, updated_at
FROM order_events
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY updated_at DESC, event_id DESC
) = 1
ORDER BY order_id;
 
