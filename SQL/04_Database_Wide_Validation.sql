-- Database-Wide Validation
USE RetailHub;
-- PHASE - 1: Referential integrity validation
-- Verify that every foreign-key reference points to an existing parent record.
SELECT
    'PRODUCTS -> CATEGORIES' AS relationship,
    COUNT(*) AS orphan_records
FROM PRODUCTS p
LEFT JOIN CATEGORIES c
    ON p.category_id = c.category_id
WHERE c.category_id IS NULL

UNION ALL

SELECT
    'ORDERS -> CUSTOMERS',
    COUNT(*)
FROM ORDERS o
LEFT JOIN CUSTOMERS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'ORDERS -> STORES',
    COUNT(*)
FROM ORDERS o
LEFT JOIN STORES s
    ON o.store_id = s.store_id
WHERE s.store_id IS NULL

UNION ALL

SELECT
    'ORDER_ITEMS -> ORDERS',
    COUNT(*)
FROM ORDER_ITEMS oi
LEFT JOIN ORDERS o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'ORDER_ITEMS -> PRODUCTS',
    COUNT(*)
FROM ORDER_ITEMS oi
LEFT JOIN PRODUCTS p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'INVENTORY -> STORES',
    COUNT(*)
FROM INVENTORY i
LEFT JOIN STORES s
    ON i.store_id = s.store_id
WHERE s.store_id IS NULL

UNION ALL

SELECT
    'INVENTORY -> PRODUCTS',
    COUNT(*)
FROM INVENTORY i
LEFT JOIN PRODUCTS p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'PAYMENTS -> ORDERS',
    COUNT(*)
FROM PAYMENTS p
LEFT JOIN ORDERS o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'RETURNS -> ORDER_ITEMS',
    COUNT(*)
FROM RETURNS r
LEFT JOIN ORDER_ITEMS oi
    ON r.order_item_id = oi.order_item_id
WHERE oi.order_item_id IS NULL;

-- PHASE-2: Cross-table business-rule validation
-- 2.1 Customer registration date vs. order date
SELECT
    o.order_id,
    o.customer_id,
    c.registration_date,
    o.order_date
FROM ORDERS o
JOIN CUSTOMERS c
    ON o.customer_id = c.customer_id
WHERE DATE(o.order_date) < c.registration_date;

-- 2.2 Store operating dates vs. order date
SELECT
    o.order_id,
    o.store_id,
    s.store_name,
    s.store_status,
    s.opening_date,
    s.closing_date,
    o.order_date
FROM ORDERS o
JOIN STORES s
    ON o.store_id = s.store_id
WHERE DATE(o.order_date) < s.opening_date
   OR (
       s.closing_date IS NOT NULL
       AND DATE(o.order_date) >= s.closing_date
   );
-- 2.3 Product creation date vs. order date
SELECT
    oi.order_id,
    oi.product_id,
    p.product_name,
    p.created_at,
    o.order_date
FROM ORDER_ITEMS oi
JOIN PRODUCTS p
    ON oi.product_id = p.product_id
JOIN ORDERS o
    ON oi.order_id = o.order_id
WHERE DATE(o.order_date) < DATE(p.created_at);

-- 2.4: Inventory consistency
SELECT
    i.inventory_id,
    i.store_id,
    s.store_name,
    s.store_status,
    i.product_id,
    p.product_name,
    p.is_active,
    i.stock_quantity
FROM INVENTORY i
JOIN STORES s
    ON i.store_id = s.store_id
JOIN PRODUCTS p
    ON i.product_id = p.product_id
WHERE
    (s.store_status = 'Inactive' AND i.stock_quantity <> 0)
    OR
    (p.is_active = FALSE AND i.stock_quantity <> 0);

-- 2.5 – Payment consistency validation
-- A. Successful payments vs. order totals
WITH order_totals AS (
    SELECT
        order_id,
        SUM((quantity * unit_price) - discount_amount) AS order_total
    FROM ORDER_ITEMS
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(
            CASE
                WHEN payment_status = 'Successful' THEN amount
                ELSE 0
            END
        ) AS successful_amount
    FROM PAYMENTS
    GROUP BY order_id
)
SELECT
    o.order_id,
    ot.order_total,
    pt.successful_amount
FROM ORDERS o
JOIN order_totals ot
    ON o.order_id = ot.order_id
JOIN payment_totals pt
    ON o.order_id = pt.order_id
WHERE pt.successful_amount > ot.order_total;
-- B. Failed and Pending transactions
SELECT
    payment_status,
    COUNT(*) AS transaction_count,
    SUM(amount) AS transaction_amount
FROM PAYMENTS
WHERE payment_status IN ('Failed', 'Pending')
GROUP BY payment_status;
-- C. Every failed payment must be followed by a later successful retry
SELECT
    f.order_id,
    f.payment_id   AS failed_payment_id,
    f.payment_date AS failed_at
FROM PAYMENTS f
WHERE f.payment_status = 'Failed'
  AND NOT EXISTS (
      SELECT 1
      FROM PAYMENTS s
      WHERE s.order_id = f.order_id
        AND s.payment_status = 'Successful'
        AND s.payment_date > f.payment_date
  );
-- D. Pending orders should not have successful payments
SELECT
    order_id,
    COUNT(*) AS successful_transactions
FROM PAYMENTS
WHERE payment_status = 'Successful'
  AND order_id IN (
      SELECT order_id
      FROM PAYMENTS
      GROUP BY order_id
      HAVING SUM(payment_status = 'Pending') > 0
  )
GROUP BY order_id;
-- 2.6 – Returns consistency validation
-- A. Return quantity validation
SELECT
    r.return_id,
    oi.order_id,
    r.return_quantity,
    oi.quantity AS purchased_quantity
FROM RETURNS r
JOIN ORDER_ITEMS oi
    ON r.order_item_id = oi.order_item_id
WHERE r.return_quantity > oi.quantity;
-- B. Return-date validation
SELECT
    r.return_id,
    o.order_id,
    o.order_date,
    r.return_date,
    s.store_name,
    s.store_status,
    s.closing_date
FROM RETURNS r
JOIN ORDER_ITEMS oi
    ON r.order_item_id = oi.order_item_id
JOIN ORDERS o
    ON oi.order_id = o.order_id
JOIN STORES s
    ON o.store_id = s.store_id
WHERE r.return_date < o.order_date
   OR (
       s.closing_date IS NOT NULL
       AND r.return_date >= s.closing_date
   );
-- C. Approved refund validation
SELECT
    r.return_id,
    oi.order_id,
    p.product_name,
    r.refund_amount,
    (
        oi.quantity * oi.unit_price
    ) - oi.discount_amount AS item_total
FROM RETURNS r
JOIN ORDER_ITEMS oi
    ON r.order_item_id = oi.order_item_id
JOIN PRODUCTS p
    ON oi.product_id = p.product_id
WHERE r.return_status = 'Approved'
  AND r.refund_amount <> (
      (oi.quantity * oi.unit_price) - oi.discount_amount
  );
-- D. Requested and Rejected refund validation
SELECT
    return_id,
    return_status,
    refund_amount
FROM RETURNS
WHERE return_status IN ('Requested', 'Rejected')
  AND refund_amount <> 0;

-- 2.7 Inventory classification validation
-- A. The view must not drop or duplicate inventory records
SELECT
    (SELECT COUNT(*) FROM INVENTORY)            AS inventory_rows,
    (SELECT COUNT(*) FROM vw_inventory_status)  AS view_rows;

-- B. Every label must agree with the raw values (expected: 0 rows)
SELECT inventory_id, store_status, product_status,
       stock_quantity, reorder_level, stock_status
FROM vw_inventory_status
WHERE (stock_status = 'Inactive Store'
        AND store_status <> 'Inactive')
   OR (stock_status = 'Inactive Product'
        AND (product_status <> FALSE OR store_status = 'Inactive'))
   OR (stock_status = 'Out of Stock'
        AND (stock_quantity <> 0
             OR store_status = 'Inactive'
             OR product_status = FALSE))
   OR (stock_status = 'Low Stock'
        AND (stock_quantity = 0
             OR stock_quantity > reorder_level))
   OR (stock_status = 'In Stock'
        AND stock_quantity <= reorder_level);

-- 2.8 Order item validation
SELECT oi.order_item_id, oi.order_id, oi.quantity,
       oi.unit_price, p.unit_price AS catalogue_price,
       oi.discount_amount
FROM ORDER_ITEMS oi
JOIN PRODUCTS p ON oi.product_id = p.product_id
WHERE oi.quantity <= 0
   OR oi.unit_price <= 0
   OR oi.discount_amount < 0
   OR oi.discount_amount > oi.quantity * oi.unit_price
   OR oi.unit_price <> p.unit_price;

-- 2.9 Order status vs. returns
SELECT o.order_id, o.order_status,
       COUNT(r.return_id) AS return_records,
       SUM(r.return_status = 'Approved') AS approved_returns
FROM ORDERS o
LEFT JOIN ORDER_ITEMS oi ON o.order_id = oi.order_id
LEFT JOIN RETURNS r ON oi.order_item_id = r.order_item_id
GROUP BY o.order_id, o.order_status
HAVING (o.order_status IN ('Returned', 'Partially Returned')
        AND COUNT(r.return_id) = 0)
    OR (o.order_status NOT IN ('Returned', 'Partially Returned')
        AND SUM(r.return_status = 'Approved') > 0);