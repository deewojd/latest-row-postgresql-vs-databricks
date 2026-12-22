-- PostgreSQL: keep only the latest row per order
-- Uses a temporary table, so nothing is left behind when you disconnect.

CREATE TEMP TABLE order_events (
    event_id   INT,
    order_id   INT,
    status     TEXT,
    updated_at TIMESTAMP
);

-- The source adds a new row for every change.
INSERT INTO order_events (event_id, order_id, status, updated_at) VALUES
    (1, 1042, 'placed',    '2026-12-01 09:00:00'),
    (2, 1043, 'placed',    '2026-12-01 10:30:00'),
    (3, 1042, 'shipped',   '2026-12-02 14:00:00'),
    (4, 1044, 'placed',    '2026-12-03 08:15:00'),
    (5, 1043, 'shipped',   '2026-12-03 16:45:00'),
    (6, 1042, 'delivered', '2026-12-04 11:20:00');

-- The problem: counting rows gives 6, but there are only 3 orders.
SELECT COUNT(*)                 AS total_rows,
       COUNT(DISTINCT order_id) AS total_orders
FROM order_events;

-- The fix: rank the rows in a CTE, then filter in the outer query.
-- event_id breaks ties when two changes share the same timestamp.
WITH ranked AS (
    SELECT order_id,
           status,
           updated_at,
           ROW_NUMBER() OVER (
               PARTITION BY order_id
               ORDER BY updated_at DESC, event_id DESC
           ) AS rn
    FROM order_events
)
SELECT order_id, status, updated_at
FROM ranked
WHERE rn = 1
ORDER BY order_id;