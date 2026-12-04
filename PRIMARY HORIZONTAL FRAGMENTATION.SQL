
-- ============================================================
-- AI-ASSISTED DATABASE FRAGMENTATION
-- PRACTICAL IMPLEMENTATION
-- PRIMARY HORIZONTAL FRAGMENTATION (PHF)
-- ============================================================

-- STEP 1: EXAMINE THE ORIGINAL ORDERS TABLE

SELECT * FROM orders LIMIT 10;


-- STEP 2: ANALYZE THE STATUS ATTRIBUTE

SELECT
    status,
    COUNT(*) AS total_records
FROM orders
GROUP BY status
ORDER BY status;


-- STEP 3: DEFINE FRAGMENTATION PREDICATES
--
-- F1: status = 'Delivered'
-- F2: status IN ('Shipped', 'Processing')
-- F3: status IN ('Cancelled', 'Returned')
--
-- Fragmentation is based on the status attribute
-- of the original ORDERS relation.


-- STEP 4: REMOVE PREVIOUS FRAGMENTS IF THEY EXIST

DROP TABLE IF EXISTS orders_1;
DROP TABLE IF EXISTS orders_2;
DROP TABLE IF EXISTS orders_3;


-- STEP 5: CREATE PRIMARY HORIZONTAL FRAGMENT F1
-- Predicate: status = 'Delivered'

CREATE TABLE orders_1 AS
SELECT *
FROM orders
WHERE status = 'Delivered';


-- STEP 6: CREATE PRIMARY HORIZONTAL FRAGMENT F2
-- Predicate: status = 'Shipped' OR status = 'Processing'

CREATE TABLE orders_2 AS
SELECT *
FROM orders
WHERE status IN ('Shipped', 'Processing');


-- STEP 7: CREATE PRIMARY HORIZONTAL FRAGMENT F3
-- Predicate: status = 'Cancelled' OR status = 'Returned'

CREATE TABLE orders_3 AS
SELECT *
FROM orders
WHERE status IN ('Cancelled', 'Returned');


-- STEP 8: DISPLAY THE CREATED FRAGMENTS

SELECT * FROM orders_1 LIMIT 10;

SELECT * FROM orders_2 LIMIT 10;

SELECT * FROM orders_3 LIMIT 10;


-- STEP 9: VERIFY FRAGMENT RECORD COUNTS

SELECT 'orders_1' AS fragment, COUNT(*) AS total_records
FROM orders_1

UNION ALL

SELECT 'orders_2', COUNT(*)
FROM orders_2

UNION ALL

SELECT 'orders_3', COUNT(*)
FROM orders_3;


-- STEP 10: VERIFY COMPLETENESS
-- Check if any original order is missing from the fragments

SELECT order_id
FROM orders

EXCEPT

SELECT order_id
FROM (
    SELECT order_id FROM orders_1
    UNION
    SELECT order_id FROM orders_2
    UNION
    SELECT order_id FROM orders_3
);


-- STEP 11: VERIFY DISJOINTNESS
-- Check if any order appears in multiple fragments

SELECT order_id, COUNT(*) AS appearances
FROM (
    SELECT order_id FROM orders_1
    UNION ALL
    SELECT order_id FROM orders_2
    UNION ALL
    SELECT order_id FROM orders_3
)
GROUP BY order_id
HAVING COUNT(*) > 1;


-- STEP 12: RECONSTRUCT THE ORIGINAL RELATION

SELECT * FROM orders_1

UNION ALL

SELECT * FROM orders_2

UNION ALL

SELECT * FROM orders_3;


-- STEP 13: FINAL IMPLEMENTATION REPORT

SELECT
    1 AS step,
    'Original ORDERS table' AS operation,
    (SELECT COUNT(*) FROM orders) AS record_count,
    'Original relation' AS result

UNION ALL

SELECT
    2,
    'Fragment orders_1',
    (SELECT COUNT(*) FROM orders_1),
    'Predicate: status = Delivered'

UNION ALL

SELECT
    3,
    'Fragment orders_2',
    (SELECT COUNT(*) FROM orders_2),
    'Predicate: status = Shipped OR Processing'

UNION ALL

SELECT
    4,
    'Fragment orders_3',
    (SELECT COUNT(*) FROM orders_3),
    'Predicate: status = Cancelled OR Returned'

UNION ALL

SELECT
    5,
    'Completeness validation',
    (
        SELECT COUNT(*)
        FROM (
            SELECT order_id FROM orders
            EXCEPT
            SELECT order_id
            FROM (
                SELECT order_id FROM orders_1
                UNION
                SELECT order_id FROM orders_2
                UNION
                SELECT order_id FROM orders_3
            )
        )
    ),
    'Expected result: 0 missing records'

UNION ALL

SELECT
    6,
    'Disjointness validation',
    (
        SELECT COUNT(*)
        FROM (
            SELECT order_id
            FROM (
                SELECT order_id FROM orders_1
                UNION ALL
                SELECT order_id FROM orders_2
                UNION ALL
                SELECT order_id FROM orders_3
            )
            GROUP BY order_id
            HAVING COUNT(*) > 1
        )
    ),
    'Expected result: 0 duplicate orders'

UNION ALL

SELECT
    7,
    'Reconstruction record count',
    (
        SELECT COUNT(*)
        FROM (
            SELECT * FROM orders_1
            UNION ALL
            SELECT * FROM orders_2
            UNION ALL
            SELECT * FROM orders_3
        )
    ),
    'Should match original record count'

UNION ALL

SELECT
    8,
    'Fragmentation implementation',
    (
        SELECT COUNT(*) FROM orders_1
    ) +
    (
        SELECT COUNT(*) FROM orders_2
    ) +
    (
        SELECT COUNT(*) FROM orders_3
    ),
    'Primary Horizontal Fragmentation completed';
