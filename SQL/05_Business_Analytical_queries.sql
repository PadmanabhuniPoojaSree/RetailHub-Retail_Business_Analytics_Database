USE RetailHub;

-- 1. Sales analysis
-- A. Category-wise sales performance
SELECT
    category_name,
    SUM(total_quantity) AS total_quantity_sold,
    SUM(gross_sales) AS total_gross_sales,
    SUM(total_discount) AS total_discount,
    SUM(net_sales) AS total_net_sales
FROM vw_sales_summary
GROUP BY category_name
ORDER BY total_net_sales DESC;

-- B. Product-wise sales performance
SELECT
    product_id,
    product_name,
    SUM(total_quantity) AS total_quantity_sold,
    SUM(net_sales) AS total_net_sales
FROM vw_sales_summary
GROUP BY product_id, product_name
ORDER BY total_net_sales DESC;

-- C. Store-wise sales performance
SELECT
    store_name,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(total_quantity) AS total_quantity_sold,
    SUM(net_sales) AS total_net_sales
FROM vw_sales_summary
GROUP BY store_name
ORDER BY total_net_sales DESC;

-- D. Monthly sales trend
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    SUM(gross_sales) AS gross_sales,
    SUM(total_discount) AS total_discount,
    SUM(net_sales) AS net_sales
FROM vw_sales_summary
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- E. Year-wise sales performance
SELECT
    YEAR(order_date) AS sales_year,
    SUM(net_sales) AS total_net_sales,
    COUNT(DISTINCT order_id) AS total_orders
FROM vw_sales_summary
GROUP BY YEAR(order_date)
ORDER BY sales_year;

-- F. Average order value (AOV)
SELECT
    ROUND(AVG(order_total), 2) AS average_order_value
FROM (
    SELECT
        order_id,
        SUM(net_sales) AS order_total
    FROM vw_sales_summary
    GROUP BY order_id
) AS order_values;

-- G. Top 5 stores by sales
SELECT
    store_name,
    SUM(net_sales) AS total_net_sales
FROM vw_sales_summary
GROUP BY store_name
ORDER BY total_net_sales DESC
LIMIT 5;

-- H. Category contribution to total sales
SELECT
    category_name,
    SUM(net_sales) AS category_sales,
    ROUND(
        SUM(net_sales) * 100.0 /
        (SELECT SUM(net_sales) FROM vw_sales_summary),
        2
    ) AS sales_percentage
FROM vw_sales_summary
GROUP BY category_name
ORDER BY category_sales DESC;

-- 2. Order analysis
-- I. Order status distribution
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM ORDERS
GROUP BY order_status
ORDER BY total_orders DESC;

-- J. Monthly order volume
SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS order_month,
    COUNT(*) AS total_orders
FROM ORDERS
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY order_month;

-- K. Average number of products per order
SELECT
    ROUND(AVG(product_lines), 2) AS avg_product_lines_per_order
FROM (
    SELECT
        order_id,
        COUNT(*) AS product_lines
    FROM ORDER_ITEMS
    GROUP BY order_id
) AS order_products;

-- L. Orders with the highest order value
SELECT
    order_id,
    SUM(net_sales) AS order_value
FROM vw_sales_summary
GROUP BY order_id
ORDER BY order_value DESC
LIMIT 10;

-- M. Store-wise order status distribution
SELECT
    store_name,
    order_status,
    COUNT(DISTINCT order_id) AS total_orders
FROM vw_order_details
GROUP BY store_name, order_status
ORDER BY store_name, total_orders DESC;

-- 3. Customer analysis
-- N. Top 10 customers by sales
SELECT
    customer_id,
    customer_name,
    customer_city,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(item_total) AS total_sales
FROM vw_order_details
GROUP BY customer_id, customer_name, customer_city
ORDER BY total_sales DESC
LIMIT 10;

-- O. Customer-wise average order value
SELECT
    customer_id,
    customer_name,
    COUNT(*) AS total_orders,
    ROUND(AVG(order_total), 2) AS average_order_value
FROM (
    SELECT
        customer_id,
        customer_name,
        order_id,
        SUM(item_total) AS order_total
    FROM vw_order_details
    GROUP BY customer_id, customer_name, order_id
) AS customer_orders
GROUP BY customer_id, customer_name
ORDER BY average_order_value DESC;

-- P. Customer distribution by city
SELECT
    city,
    COUNT(*) AS total_customers
FROM CUSTOMERS
GROUP BY city
ORDER BY total_customers DESC;

-- Q. Repeat customers
SELECT
    customer_id,
    customer_name,
    COUNT(DISTINCT order_id) AS total_orders
FROM vw_order_details
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY total_orders DESC;

-- R. Customer purchase frequency classification
SELECT
    customer_id,
    customer_name,
    total_orders,
    CASE
        WHEN total_orders = 1 THEN 'One-time Customer'
        WHEN total_orders BETWEEN 2 AND 3 THEN 'Occasional Customer'
        ELSE 'Frequent Customer'
    END AS customer_segment
FROM (
    SELECT
        customer_id,
        customer_name,
        COUNT(DISTINCT order_id) AS total_orders
    FROM vw_order_details
    GROUP BY customer_id, customer_name
) AS customer_summary
ORDER BY total_orders DESC;

-- 4. Payment analysis
-- S. Overall payment position distribution
SELECT
    payment_position,
    COUNT(*) AS total_orders
FROM vw_order_payment_summary
GROUP BY payment_position;

-- T. Total successful collections
SELECT
    SUM(successful_payment) AS total_amount_collected
FROM vw_order_payment_summary;

-- U. Total outstanding balance
SELECT
    SUM(outstanding_balance) AS total_outstanding_balance
FROM vw_order_payment_summary;

-- V. Orders with outstanding balances
SELECT
    order_id,
    order_date,
    order_total,
    successful_payment,
    outstanding_balance,
    payment_position
FROM vw_order_payment_summary
WHERE outstanding_balance > 0
ORDER BY outstanding_balance DESC;

-- W. Payment method performance
SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    SUM(CASE
        WHEN payment_status = 'Successful' THEN amount
        ELSE 0
    END) AS successful_amount,
    SUM(CASE
        WHEN payment_status = 'Failed' THEN 1
        ELSE 0
    END) AS failed_transactions,
    SUM(CASE
        WHEN payment_status = 'Pending' THEN 1
        ELSE 0
    END) AS pending_transactions
FROM PAYMENTS
GROUP BY payment_method
ORDER BY successful_amount DESC;

-- X. Failed payment transactions and successful retries
SELECT
    order_id,
    COUNT(*) AS total_attempts,
    SUM(CASE WHEN payment_status = 'Failed' THEN 1 ELSE 0 END)
        AS failed_attempts,
    SUM(CASE WHEN payment_status = 'Successful' THEN 1 ELSE 0 END)
        AS successful_attempts
FROM PAYMENTS
GROUP BY order_id
HAVING failed_attempts > 0
ORDER BY order_id;

-- 5. Returns and refund analysis
-- Y. Return status distribution
SELECT
    return_status,
    COUNT(*) AS total_returns
FROM vw_returns_summary
GROUP BY return_status;

-- Z. Refund amount by product
SELECT
    product_name,
    SUM(return_quantity) AS total_returned_quantity,
    SUM(refund_amount) AS total_refund_amount
FROM vw_returns_summary
WHERE return_status = 'Approved'
GROUP BY product_name
ORDER BY total_refund_amount DESC;

-- AA. Return reasons analysis
SELECT
    return_reason,
    COUNT(*) AS total_return_requests,
    SUM(CASE
        WHEN return_status = 'Approved' THEN 1
        ELSE 0
    END) AS approved_returns,
    SUM(refund_amount) AS total_refund_amount
FROM vw_returns_summary
GROUP BY return_reason
ORDER BY total_return_requests DESC;

-- AB. Store-wise refund analysis
SELECT
    store_name,
    COUNT(*) AS approved_returns,
    SUM(refund_amount) AS total_refunds
FROM vw_returns_summary
WHERE return_status = 'Approved'
GROUP BY store_name
ORDER BY total_refunds DESC;

-- AC. Monthly refund trend
SELECT
    DATE_FORMAT(return_date, '%Y-%m') AS return_month,
    COUNT(*) AS total_approved_returns,
    SUM(refund_amount) AS total_refunds
FROM vw_returns_summary
WHERE return_status = 'Approved'
GROUP BY DATE_FORMAT(return_date, '%Y-%m')
ORDER BY return_month;

-- 6. Inventory analysis
-- AD. Inventory status distribution
SELECT
    stock_status,
    COUNT(*) AS inventory_records
FROM vw_inventory_status
GROUP BY stock_status
ORDER BY inventory_records DESC;

-- AE. Products requiring restocking
SELECT
    store_name,
    product_name,
    stock_quantity,
    reorder_level,
    stock_status
FROM vw_inventory_status
WHERE stock_status IN ('Low Stock', 'Out of Stock')
ORDER BY stock_status, stock_quantity;

-- AF. Store-wise inventory availability
SELECT
    store_name,
    SUM(stock_quantity) AS total_stock_quantity,
    COUNT(*) AS total_inventory_records
FROM vw_inventory_status
WHERE store_status = 'Active'
  AND product_status = TRUE
GROUP BY store_name
ORDER BY total_stock_quantity DESC;

-- AG. Category-wise inventory availability
SELECT
    category_name,
    SUM(stock_quantity) AS total_stock_quantity,
    COUNT(*) AS product_store_combinations
FROM vw_inventory_status
WHERE store_status = 'Active'
  AND product_status = TRUE
GROUP BY category_name
ORDER BY total_stock_quantity DESC;

-- AH. Products with zero stock across all active stores
SELECT
    i.product_id,
    i.product_name,
    COUNT(DISTINCT i.store_id) AS active_store_count,
    SUM(i.stock_quantity) AS total_stock
FROM vw_inventory_status i
WHERE i.store_status = 'Active'
  AND i.product_status = TRUE
GROUP BY i.product_id, i.product_name
HAVING COUNT(DISTINCT i.store_id) = (
    SELECT COUNT(*)
    FROM STORES
    WHERE store_status = 'Active'
)
AND SUM(i.stock_quantity) = 0;

-- 7. Advanced business analysis
-- AI. Rank products within each category by sales
WITH product_sales AS (
    SELECT
        category_name,
        product_id,
        product_name,
        SUM(net_sales) AS total_sales
    FROM vw_sales_summary
    GROUP BY category_name, product_id, product_name
)
SELECT
    category_name,
    product_name,
    total_sales,
    DENSE_RANK() OVER (
        PARTITION BY category_name
        ORDER BY total_sales DESC
    ) AS category_rank
FROM product_sales;

-- AJ. Rank stores by total sales
WITH store_sales AS (
    SELECT
        store_name,
        SUM(net_sales) AS total_sales
    FROM vw_sales_summary
    GROUP BY store_name
)
SELECT
    store_name,
    total_sales,
    RANK() OVER (ORDER BY total_sales DESC) AS sales_rank
FROM store_sales;

-- AK. Running monthly sales total
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
        SUM(net_sales) AS monthly_sales
    FROM vw_sales_summary
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT
    sales_month,
    monthly_sales,
    SUM(monthly_sales) OVER (
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_sales
FROM monthly_sales
ORDER BY sales_month;

-- AL. Month-over-month sales growth
WITH RECURSIVE month_calendar AS (
    SELECT DATE('2020-08-01') AS sales_month

    UNION ALL

    SELECT DATE_ADD(sales_month, INTERVAL 1 MONTH)
    FROM month_calendar
    WHERE sales_month < '2023-09-01'
),

monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m-01') AS sales_month,
        SUM(net_sales) AS monthly_sales
    FROM vw_sales_summary
    GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
),

complete_monthly_sales AS (
    SELECT
        mc.sales_month,
        COALESCE(ms.monthly_sales, 0) AS monthly_sales
    FROM month_calendar mc
    LEFT JOIN monthly_sales ms
        ON mc.sales_month = ms.sales_month
),

sales_comparison AS (
    SELECT
        sales_month,
        monthly_sales,
        LAG(monthly_sales) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales
    FROM complete_monthly_sales
)

SELECT
    DATE_FORMAT(sales_month, '%Y-%m') AS sales_month,
    monthly_sales,
    previous_month_sales,
    ROUND(
        (monthly_sales - previous_month_sales)
        * 100.0 / NULLIF(previous_month_sales, 0),
        2
    ) AS growth_percentage
FROM sales_comparison
ORDER BY sales_month;

-- AM. Top 3 products in each store
WITH product_store_sales AS (
    SELECT
        store_name,
        product_id,
        product_name,
        SUM(net_sales) AS total_sales
    FROM vw_sales_summary
    GROUP BY store_name, product_id, product_name
),
ranked_products AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY store_name
            ORDER BY total_sales DESC
        ) AS product_rank
    FROM product_store_sales
)
SELECT *
FROM ranked_products
WHERE product_rank <= 3
ORDER BY store_name, product_rank;

-- AN. Customers contributing to the top 80% of sales
WITH customer_sales AS (
    SELECT
        customer_id,
        customer_name,
        SUM(item_total) AS total_sales
    FROM vw_order_details
    GROUP BY customer_id, customer_name
),
customer_contribution AS (
    SELECT
        *,
        SUM(total_sales) OVER (
            ORDER BY total_sales DESC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_sales,
        SUM(total_sales) OVER () AS overall_sales
    FROM customer_sales
)
SELECT
    customer_id,
    customer_name,
    total_sales,
    ROUND(cumulative_sales * 100.0 / overall_sales, 2)
        AS cumulative_sales_percentage
FROM customer_contribution
WHERE (cumulative_sales - total_sales) * 100.0 / overall_sales < 80
ORDER BY total_sales DESC;

-- AO. Return rate by product
WITH product_sales AS (
    SELECT
        product_id,
        product_name,
        SUM(total_quantity) AS quantity_sold
    FROM vw_sales_summary
    GROUP BY product_id, product_name
),
product_returns AS (
    SELECT
        product_id,
        SUM(return_quantity) AS quantity_returned
    FROM vw_returns_summary
    WHERE return_status = 'Approved'
    GROUP BY product_id
)
SELECT
    ps.product_name,
    ps.quantity_sold,
    COALESCE(pr.quantity_returned, 0) AS quantity_returned,
    ROUND(
        COALESCE(pr.quantity_returned, 0) * 100.0
        / NULLIF(ps.quantity_sold, 0),
        2
    ) AS return_rate_percentage
FROM product_sales ps
LEFT JOIN product_returns pr
    ON ps.product_id = pr.product_id
ORDER BY return_rate_percentage DESC;

-- AP. Store-wise sales after approved refunds
WITH sales AS (
    SELECT
        s.store_id,
        s.store_name,
        SUM(vs.net_sales) AS original_sales
    FROM vw_sales_summary vs
    JOIN ORDERS o
        ON vs.order_id = o.order_id
    JOIN STORES s
        ON o.store_id = s.store_id
    GROUP BY s.store_id, s.store_name
),
refunds AS (
    SELECT
        store_id,
        SUM(refund_amount) AS total_refunds
    FROM vw_returns_summary
    WHERE return_status = 'Approved'
    GROUP BY store_id
)
SELECT
    s.store_name,
    s.original_sales,
    COALESCE(r.total_refunds, 0) AS total_refunds,
    s.original_sales - COALESCE(r.total_refunds, 0)
        AS sales_after_refunds
FROM sales s
LEFT JOIN refunds r
    ON s.store_id = r.store_id
ORDER BY sales_after_refunds DESC;

-- AQ. Compare each category's sales with the overall average category sales
WITH category_sales AS (
    SELECT
        category_name,
        SUM(net_sales) AS total_sales
    FROM vw_sales_summary
    GROUP BY category_name
)
SELECT
    category_name,
    total_sales,
    ROUND(AVG(total_sales) OVER (), 2) AS average_category_sales,
    CASE
        WHEN total_sales > AVG(total_sales) OVER ()
            THEN 'Above Average'
        WHEN total_sales < AVG(total_sales) OVER ()
            THEN 'Below Average'
        ELSE 'Equal to Average'
    END AS sales_comparison
FROM category_sales
ORDER BY total_sales DESC;

-- AR. Active vs. inactive store performance
WITH store_sales AS (
    SELECT
        s.store_id,
        s.store_name,
        s.store_status,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(vs.net_sales) AS original_sales
    FROM STORES s
    JOIN ORDERS o
        ON s.store_id = o.store_id
    JOIN vw_sales_summary vs
        ON o.order_id = vs.order_id
    GROUP BY
        s.store_id,
        s.store_name,
        s.store_status
),

store_refunds AS (
    SELECT
        store_id,
        SUM(refund_amount) AS total_refunds
    FROM vw_returns_summary
    WHERE return_status = 'Approved'
    GROUP BY store_id
)

SELECT
    ss.store_status,
    COUNT(ss.store_id) AS total_stores,
    SUM(ss.total_orders) AS total_orders,
    SUM(ss.original_sales) AS original_sales,
    SUM(COALESCE(sr.total_refunds, 0)) AS total_refunds,
    SUM(ss.original_sales)
        - SUM(COALESCE(sr.total_refunds, 0)) AS sales_after_refunds,
    ROUND(
        SUM(ss.original_sales) / NULLIF(SUM(ss.total_orders), 0),
        2
    ) AS average_order_value
FROM store_sales ss
LEFT JOIN store_refunds sr
    ON ss.store_id = sr.store_id
GROUP BY ss.store_status;

-- AS. Monthly successful payment collection trend
WITH RECURSIVE month_calendar AS (
    SELECT DATE('2020-01-01') AS payment_month

    UNION ALL

    SELECT DATE_ADD(payment_month, INTERVAL 1 MONTH)
    FROM month_calendar
    WHERE payment_month < '2023-09-01'
),

monthly_collections AS (
    SELECT
        DATE_FORMAT(payment_date, '%Y-%m-01') AS payment_month,
        COUNT(*) AS successful_transactions,
        COUNT(DISTINCT order_id) AS orders_with_collections,
        SUM(amount) AS total_collections
    FROM PAYMENTS
    WHERE payment_status = 'Successful'
    GROUP BY DATE_FORMAT(payment_date, '%Y-%m-01')
),

complete_collections AS (
    SELECT
        mc.payment_month,
        COALESCE(mcol.successful_transactions, 0)
            AS successful_transactions,
        COALESCE(mcol.orders_with_collections, 0)
            AS orders_with_collections,
        COALESCE(mcol.total_collections, 0) AS total_collections
    FROM month_calendar mc
    LEFT JOIN monthly_collections mcol
        ON mc.payment_month = mcol.payment_month
)

SELECT
    DATE_FORMAT(payment_month, '%Y-%m') AS payment_month,
    successful_transactions,
    orders_with_collections,
    total_collections,
    LAG(total_collections) OVER (
        ORDER BY payment_month
    ) AS previous_month_collections,
    ROUND(
        (total_collections - LAG(total_collections) OVER (
            ORDER BY payment_month
        )) * 100.0
        / NULLIF(
            LAG(total_collections) OVER (
                ORDER BY payment_month
            ), 0
        ),
        2
    ) AS collection_growth_percentage
FROM complete_collections
ORDER BY payment_month;

-- AT. Historical performance of inactive stores before closure
WITH monthly_store_sales AS (
    SELECT
        s.store_id,
        DATE_FORMAT(o.order_date, '%Y-%m-01') AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(vs.net_sales) AS monthly_sales
    FROM STORES s
    JOIN ORDERS o
        ON s.store_id = o.store_id
    JOIN vw_sales_summary vs
        ON o.order_id = vs.order_id
    WHERE s.store_status = 'Inactive'
    GROUP BY
        s.store_id,
        DATE_FORMAT(o.order_date, '%Y-%m-01')
)

SELECT
    s.store_id,
    s.store_name,
    s.opening_date,
    s.closing_date,
    DATE_FORMAT(mss.sales_month, '%Y-%m') AS sales_month,
    TIMESTAMPDIFF(
        MONTH,
        mss.sales_month,
        DATE_FORMAT(s.closing_date, '%Y-%m-01')
    ) AS months_before_closure,
    mss.total_orders,
    mss.monthly_sales,
    ROUND(
        mss.monthly_sales / mss.total_orders,
        2
    ) AS average_order_value
FROM monthly_store_sales mss
JOIN STORES s
    ON mss.store_id = s.store_id
ORDER BY
    s.store_id,
    mss.sales_month;
-- 
-- AU. Customer sales contribution by city
WITH city_sales AS (
    SELECT
        customer_city,
        COUNT(DISTINCT customer_id) AS total_customers,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(item_total) AS total_sales
    FROM vw_order_details
    GROUP BY customer_city
)

SELECT
    customer_city,
    total_customers,
    total_orders,
    total_sales,
    ROUND(
        total_sales / NULLIF(total_orders, 0),
        2
    ) AS average_order_value,
    ROUND(
        total_sales * 100.0
        / SUM(total_sales) OVER (),
        2
    ) AS sales_contribution_percentage
FROM city_sales
ORDER BY total_sales DESC;

-- AV. Category-wise discount analysis
SELECT
    category_name,
    COUNT(*) AS total_items_sold,
    SUM(CASE WHEN total_discount > 0 THEN 1 ELSE 0 END)
        AS discounted_items,
    SUM(gross_sales)    AS gross_sales,
    SUM(total_discount) AS total_discount,
    ROUND(
        SUM(total_discount) * 100.0 / NULLIF(SUM(gross_sales), 0),
        2
    ) AS discount_percentage
FROM vw_sales_summary
GROUP BY category_name
ORDER BY total_discount DESC;
