USE RetailHub;

-- vw_order_details
CREATE VIEW vw_order_details AS

SELECT
    o.order_id,
    oi.order_item_id,
    o.order_date,
    o.order_status,

    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,
    c.city AS customer_city,

    s.store_id,
    s.store_name,

    p.product_id,
    p.product_name,
    cat.category_name,

    oi.quantity,
    oi.unit_price,
    oi.discount_amount,

    (
        oi.quantity * oi.unit_price
    ) - oi.discount_amount AS item_total

FROM ORDERS o

JOIN CUSTOMERS c
    ON o.customer_id = c.customer_id

JOIN STORES s
    ON o.store_id = s.store_id

JOIN ORDER_ITEMS oi
    ON o.order_id = oi.order_id

JOIN PRODUCTS p
    ON oi.product_id = p.product_id

JOIN CATEGORIES cat
    ON p.category_id = cat.category_id;
-- 
-- vw_order_details
CREATE VIEW vw_sales_summary AS

SELECT
    order_id,
    order_date,
    order_status,
    store_name,
    category_name,
    product_id,
    product_name,

    quantity AS total_quantity,

    (quantity * unit_price) AS gross_sales,

    discount_amount AS total_discount,

    item_total AS net_sales

FROM vw_order_details;
--
-- vw_order_payment_summary
CREATE VIEW vw_order_payment_summary AS

WITH order_totals AS (
    SELECT
        order_id,
        SUM(
            (quantity * unit_price) - discount_amount
        ) AS order_total
    FROM ORDER_ITEMS
    GROUP BY order_id
),

payment_totals AS (
    SELECT
        order_id,

        SUM(
            CASE
                WHEN payment_status = 'Successful'
                THEN amount
                ELSE 0
            END
        ) AS successful_payment,

        SUM(
            CASE
                WHEN payment_status = 'Pending'
                THEN amount
                ELSE 0
            END
        ) AS pending_payment,

        SUM(
            CASE
                WHEN payment_status = 'Failed'
                THEN amount
                ELSE 0
            END
        ) AS failed_payment

    FROM PAYMENTS
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.order_date,
    o.order_status,

    ot.order_total,

    COALESCE(pt.successful_payment, 0)
        AS successful_payment,

    COALESCE(pt.pending_payment, 0)
        AS pending_payment,

    COALESCE(pt.failed_payment, 0)
        AS failed_payment,

    ot.order_total -
        COALESCE(pt.successful_payment, 0)
        AS outstanding_balance,

    CASE
        WHEN COALESCE(pt.successful_payment, 0) = 0
            THEN 'Unpaid'

        WHEN COALESCE(pt.successful_payment, 0) < ot.order_total
            THEN 'Partially Paid'

        ELSE 'Fully Paid'
    END AS payment_position

FROM ORDERS o

JOIN order_totals ot
    ON o.order_id = ot.order_id

LEFT JOIN payment_totals pt
    ON o.order_id = pt.order_id;

--
-- vw_returns_summary
CREATE VIEW vw_returns_summary AS

SELECT
    r.return_id,
    o.order_id,
    o.order_date,
    r.return_date,

    s.store_id,
    s.store_name,

    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)
        AS customer_name,

    p.product_id,
    p.product_name,

    r.return_quantity,
    r.return_reason,

    (
        oi.quantity * oi.unit_price
    ) - oi.discount_amount AS original_item_total,

    r.refund_amount,
    r.return_status

FROM RETURNS r

JOIN ORDER_ITEMS oi
    ON r.order_item_id = oi.order_item_id

JOIN ORDERS o
    ON oi.order_id = o.order_id

JOIN STORES s
    ON o.store_id = s.store_id

JOIN CUSTOMERS c
    ON o.customer_id = c.customer_id

JOIN PRODUCTS p
    ON oi.product_id = p.product_id;
--
-- vw_inventory_status
CREATE VIEW vw_inventory_status AS

SELECT
    i.inventory_id,

    s.store_id,
    s.store_name,
    s.store_status,

    p.product_id,
    p.product_name,
    c.category_name,

    p.is_active AS product_status,

    i.stock_quantity,
    i.reorder_level,
    i.last_updated,

    CASE
        WHEN s.store_status = 'Inactive'
            THEN 'Inactive Store'

        WHEN p.is_active = FALSE
            THEN 'Inactive Product'

        WHEN i.stock_quantity = 0
            THEN 'Out of Stock'

        WHEN i.stock_quantity <= i.reorder_level
            THEN 'Low Stock'

        ELSE 'In Stock'
    END AS stock_status

FROM INVENTORY i

JOIN STORES s
    ON i.store_id = s.store_id

JOIN PRODUCTS p
    ON i.product_id = p.product_id

JOIN CATEGORIES c
    ON p.category_id = c.category_id;
--
--