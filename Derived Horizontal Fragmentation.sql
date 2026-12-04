

-- AI-ASSISTED DATABASE FRAGMENTATION
-- PRACTICAL IMPLEMENTATION
-- DERIVED HORIZONTAL FRAGMENTATION (DHF)
-- Parent relation: ORDERS
-- Child relation: ORDER_ITEMS
-- Foreign key relationship: ORDER_ITEMS.order_id
--                         -> ORDERS.order_id
--
-- Prerequisite:
-- orders_1, orders_2 and orders_3 must already exist
-- from the Primary Horizontal Fragmentation (PHF).


-- STEP 1: EXAMINE THE ORIGINAL ORDER_ITEMS TABLE

SELECT * FROM order_items LIMIT 10;


-- STEP 2: EXAMINE THE RELATIONSHIP BETWEEN ORDERS AND ORDER_ITEMS

SELECT
    o.order_id,
    o.status,
    oi.item_id,
    oi.product_id,
    oi.quantity,
    oi.unit_price
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
LIMIT 10;


-- STEP 3: DISPLAY THE PRIMARY FRAGMENTS OF ORDERS

SELECT * FROM orders_1 LIMIT 10;

SELECT * FROM orders_2 LIMIT 10;

SELECT * FROM orders_3 LIMIT 10;


-- STEP 4: DEFINE DERIVED HORIZONTAL FRAGMENTATION
--
-- DHF is based on the fragmentation of the parent relation ORDERS.
--
-- F1: ORDER_ITEMS rows whose order_id belongs to orders_1
--
-- F2: ORDER_ITEMS rows whose order_id belongs to orders_2
--
-- F3: ORDER_ITEMS rows whose order_id belongs to orders_3
--
-- Semijoin-equivalent filtering is implemented using IN.


-- STEP 5: REMOVE PREVIOUS DHF FRAGMENTS IF THEY EXIST

DROP TABLE IF EXISTS order_items_1;
DROP TABLE IF EXISTS order_items_2;
DROP TABLE IF EXISTS order_items_3;


-- STEP 6: CREATE DERIVED FRAGMENT F1
-- Derived from orders_1 (Delivered)

CREATE TABLE order_items_1 AS
SELECT oi.*
FROM order_items AS oi
WHERE oi.order_id IN (
    SELECT order_id
    FROM orders_1
);


-- STEP 7: CREATE DERIVED FRAGMENT F2
-- Derived from orders_2 (Shipped and Processing)

CREATE TABLE order_items_2 AS
SELECT oi.*
FROM order_items AS oi
WHERE oi.order_id IN (
    SELECT order_id
    FROM orders_2
);


-- STEP 8: CREATE DERIVED FRAGMENT F3
-- Derived from orders_3 (Cancelled and Returned)

CREATE TABLE order_items_3 AS
SELECT oi.*
FROM order_items AS oi
WHERE oi.order_id IN (
    SELECT order_id
    FROM orders_3
);


-- STEP 9: DISPLAY THE DERIVED FRAGMENTS

SELECT * FROM order_items_1 LIMIT 10;

SELECT * FROM order_items_2 LIMIT 10;

SELECT * FROM order_items_3 LIMIT 10;


-- STEP 10: VERIFY DERIVED FRAGMENT RECORD COUNTS

SELECT 'order_items_1' AS fragment, COUNT(*) AS total_records
FROM order_items_1

UNION ALL

SELECT 'order_items_2', COUNT(*)
FROM order_items_2

UNION ALL

SELECT 'order_items_3', COUNT(*)
FROM order_items_3;


-- STEP 11: VERIFY COMPLETENESS
-- Find item_id records missing from the derived fragments

SELECT item_id
FROM order_items

EXCEPT

SELECT item_id
FROM (
    SELECT item_id FROM order_items_1
    UNION
    SELECT item_id FROM order_items_2
    UNION
    SELECT item_id FROM order_items_3
);


-- STEP 12: VERIFY DISJOINTNESS
-- Find item_id records appearing in more than one fragment

SELECT item_id, COUNT(*) AS appearances
FROM (
    SELECT item_id FROM order_items_1
    UNION ALL
    SELECT item_id FROM order_items_2
    UNION ALL
    SELECT item_id FROM order_items_3
)
GROUP BY item_id
HAVING COUNT(*) > 1;


-- STEP 13: RECONSTRUCT THE ORIGINAL ORDER_ITEMS RELATION

SELECT * FROM order_items_1

UNION ALL

SELECT * FROM order_items_2

UNION ALL

SELECT * FROM order_items_3;


-- STEP 14: VERIFY UNMATCHED ORDER_ITEMS
-- Check whether any order_items record references an order
-- that is not present in the parent orders relation.

SELECT oi.item_id, oi.order_id
FROM order_items AS oi
LEFT JOIN orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- STEP 15: FINAL DHF IMPLEMENTATION REPORT

SELECT
    1 AS step,
    'Original ORDER_ITEMS table' AS operation,
    (SELECT COUNT(*) FROM order_items) AS record_count,
    'Original relation' AS result

UNION ALL

SELECT
    2,
    'Derived fragment order_items_1',
    (SELECT COUNT(*) FROM order_items_1),
    'Derived from orders_1 (Delivered)'

UNION ALL

SELECT
    3,
    'Derived fragment order_items_2',
    (SELECT COUNT(*) FROM order_items_2),
    'Derived from orders_2 (Shipped and Processing)'

UNION ALL

SELECT
    4,
    'Derived fragment order_items_3',
    (SELECT COUNT(*) FROM order_items_3),
    'Derived from orders_3 (Cancelled and Returned)'

UNION ALL

SELECT
    5,
    'Completeness validation',
    (
        SELECT COUNT(*)
        FROM (
            SELECT item_id FROM order_items
            EXCEPT
            SELECT item_id
            FROM (
                SELECT item_id FROM order_items_1
                UNION
                SELECT item_id FROM order_items_2
                UNION
                SELECT item_id FROM order_items_3
            )
        )
    ),
    'Expected result: 0 missing items'

UNION ALL

SELECT
    6,
    'Disjointness validation',
    (
        SELECT COUNT(*)
        FROM (
            SELECT item_id
            FROM (
                SELECT item_id FROM order_items_1
                UNION ALL
                SELECT item_id FROM order_items_2
                UNION ALL
                SELECT item_id FROM order_items_3
            )
            GROUP BY item_id
            HAVING COUNT(*) > 1
        )
    ),
    'Expected result: 0 duplicate items'

UNION ALL

SELECT
    7,
    'Reconstruction record count',
    (
        SELECT COUNT(*)
        FROM (
            SELECT * FROM order_items_1
            UNION ALL
            SELECT * FROM order_items_2
            UNION ALL
            SELECT * FROM order_items_3
        )
    ),
    'Should match original ORDER_ITEMS count'

UNION ALL

SELECT
    8,
    'DHF implementation',
    (
        SELECT COUNT(*) FROM order_items_1
    ) +
    (
        SELECT COUNT(*) FROM order_items_2
    ) +
    (
        SELECT COUNT(*) FROM order_items_3
    ),
    'Derived Horizontal Fragmentation completed';
