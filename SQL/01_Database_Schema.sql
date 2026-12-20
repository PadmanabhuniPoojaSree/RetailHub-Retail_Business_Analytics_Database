CREATE DATABASE RetailHub;

USE RetailHub;

-- CUSTOMERS TABLE CREATION
CREATE TABLE CUSTOMERS (
    customer_id INT AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(15) NOT NULL,
    gender VARCHAR(20),
    date_of_birth DATE,
    door_number VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    pincode VARCHAR(6) NOT NULL,
    registration_date DATE NOT NULL DEFAULT (CURRENT_DATE),

    CONSTRAINT pk_customers
        PRIMARY KEY (customer_id),

    CONSTRAINT uq_customers_full_name
        UNIQUE (first_name, last_name),

    CONSTRAINT uq_customers_email
        UNIQUE (email),

    CONSTRAINT uq_customers_phone
        UNIQUE (phone),

    CONSTRAINT chk_customers_phone
        CHECK (phone REGEXP '^[6-9][0-9]{9}$'),

    CONSTRAINT chk_customers_gender
        CHECK (
            gender IS NULL
            OR gender IN ('Male', 'Female')
        ),

    CONSTRAINT chk_customers_pincode
        CHECK (pincode REGEXP '^[1-9][0-9]{5}$'),

    CONSTRAINT chk_customers_registration_date
        CHECK (
            registration_date BETWEEN '2020-01-01'
            AND '2023-09-30'
        )

) AUTO_INCREMENT = 100000;

-- CATEGORIES TABLE CREATION
CREATE TABLE CATEGORIES (
    category_id INT AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,

    CONSTRAINT pk_categories
        PRIMARY KEY (category_id),

    CONSTRAINT uq_categories_name
        UNIQUE (category_name)

) AUTO_INCREMENT = 200000;

-- PRODUCTS TABLE CREATION
CREATE TABLE PRODUCTS (
    product_id INT AUTO_INCREMENT,
    category_id INT NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    sku VARCHAR(50) NOT NULL,
    brand VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL,

    CONSTRAINT pk_products
        PRIMARY KEY (product_id),

    CONSTRAINT fk_products_categories
        FOREIGN KEY (category_id)
        REFERENCES CATEGORIES(category_id),

    CONSTRAINT uq_products_sku
        UNIQUE (sku),

    CONSTRAINT chk_products_price
        CHECK (unit_price >= 0),

    CONSTRAINT chk_products_created_at
        CHECK (
            created_at BETWEEN '2018-07-01 00:00:00'
            AND '2019-12-31 23:59:59'
        )

) AUTO_INCREMENT = 300000;

-- STORES TABLE CREATION
CREATE TABLE STORES (
    store_id INT AUTO_INCREMENT,
    store_name VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    pincode VARCHAR(6) NOT NULL,
    phone VARCHAR(15) NOT NULL,
    opening_date DATE NOT NULL,
    store_status VARCHAR(20) NOT NULL,

    CONSTRAINT pk_stores
        PRIMARY KEY (store_id),

    CONSTRAINT uq_stores_phone
        UNIQUE (phone),

    CONSTRAINT chk_stores_pincode
        CHECK (pincode REGEXP '^[1-9][0-9]{5}$'),

    CONSTRAINT chk_stores_phone
        CHECK (phone REGEXP '^[6-9][0-9]{9}$'),

    CONSTRAINT chk_stores_opening_date
        CHECK (
            opening_date BETWEEN '2020-01-01'
            AND '2022-12-31'
        ),

    CONSTRAINT chk_stores_status
        CHECK (store_status IN ('Active', 'Inactive'))

) AUTO_INCREMENT = 400000;

-- adding new column 'closing_date' to the STORES table
ALTER TABLE STORES
    ADD COLUMN closing_date DATE NULL,
    ADD CONSTRAINT chk_stores_closing_date
        CHECK (
            closing_date IS NULL
            OR closing_date >= opening_date
        );
-- 
-- ORDERS TABLE CREATION
CREATE TABLE ORDERS (
    order_id INT AUTO_INCREMENT,
    customer_id INT NOT NULL,
    store_id INT NOT NULL,
    order_date DATETIME NOT NULL,
    order_status VARCHAR(30) NOT NULL,

    CONSTRAINT pk_orders
        PRIMARY KEY (order_id),

    CONSTRAINT fk_orders_customers
        FOREIGN KEY (customer_id)
        REFERENCES CUSTOMERS(customer_id),

    CONSTRAINT fk_orders_stores
        FOREIGN KEY (store_id)
        REFERENCES STORES(store_id),

    CONSTRAINT chk_orders_status
        CHECK (
            order_status IN (
                'Placed',
                'Processing',
                'Ready for Pickup',
                'Completed',
                'Returned'
            )
        ),

    CONSTRAINT chk_orders_date
        CHECK (
            order_date BETWEEN '2020-01-01 00:00:00'
            AND '2023-09-30 23:59:59'
        )

) AUTO_INCREMENT = 500000;

-- adding a new value for ORDER_STATUS column
ALTER TABLE ORDERS
DROP CHECK chk_orders_status;

ALTER TABLE ORDERS
ADD CONSTRAINT chk_orders_status
CHECK (
    order_status IN (
        'Placed',
        'Processing',
        'Ready for Pickup',
        'Completed',
        'Partially Returned',
        'Returned'
    )
);

-- ORDER_ITEMS TABLE CREATION
CREATE TABLE ORDER_ITEMS (
    order_item_id INT AUTO_INCREMENT,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT pk_order_items
        PRIMARY KEY (order_item_id),

    CONSTRAINT fk_order_items_orders
        FOREIGN KEY (order_id)
        REFERENCES ORDERS(order_id),

    CONSTRAINT fk_order_items_products
        FOREIGN KEY (product_id)
        REFERENCES PRODUCTS(product_id),

    CONSTRAINT uq_order_items_order_product
        UNIQUE (order_id, product_id),

    CONSTRAINT chk_order_items_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_order_items_unit_price
        CHECK (unit_price > 0),

    CONSTRAINT chk_order_items_discount
        CHECK (discount_amount >= 0),

    CONSTRAINT chk_order_items_discount_limit
        CHECK (discount_amount <= quantity * unit_price)

) AUTO_INCREMENT = 600000;

-- INVENTORY TABLE CREATION
CREATE TABLE INVENTORY (
    inventory_id INT AUTO_INCREMENT,
    store_id INT NOT NULL,
    product_id INT NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    reorder_level INT NOT NULL DEFAULT 5,
    last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_inventory
        PRIMARY KEY (inventory_id),

    CONSTRAINT fk_inventory_stores
        FOREIGN KEY (store_id)
        REFERENCES STORES(store_id),

    CONSTRAINT fk_inventory_products
        FOREIGN KEY (product_id)
        REFERENCES PRODUCTS(product_id),

    CONSTRAINT uq_inventory_store_product
        UNIQUE (store_id, product_id),

    CONSTRAINT chk_inventory_stock
        CHECK (stock_quantity >= 0),

    CONSTRAINT chk_inventory_reorder
        CHECK (reorder_level >= 0)

) AUTO_INCREMENT = 700000;

-- PAYMENTS TABLE CREATION

CREATE TABLE PAYMENTS (
    payment_id INT AUTO_INCREMENT,
    order_id INT NOT NULL,
    payment_date DATETIME NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(30) NOT NULL,
    transaction_reference VARCHAR(100),

    CONSTRAINT pk_payments
        PRIMARY KEY (payment_id),

    CONSTRAINT fk_payments_orders
        FOREIGN KEY (order_id)
        REFERENCES ORDERS(order_id),

    CONSTRAINT uq_payments_transaction
        UNIQUE (transaction_reference),

    CONSTRAINT chk_payments_method
        CHECK (
            payment_method IN (
                'UPI',
                'Credit Card',
                'Debit Card',
                'Cash',
                'Net Banking'
            )
        ),

    CONSTRAINT chk_payments_amount
        CHECK (amount > 0),

    CONSTRAINT chk_payments_status
        CHECK (
            payment_status IN (
                'Pending',
                'Successful',
                'Failed'
            )
        ),

    CONSTRAINT chk_payments_date
        CHECK (
            payment_date BETWEEN '2020-01-01 00:00:00'
            AND '2023-09-30 23:59:59'
        )

) AUTO_INCREMENT = 800000;


-- RETURNS TABLE CREATION
CREATE TABLE RETURNS (
    return_id INT AUTO_INCREMENT,
    order_item_id INT NOT NULL,
    return_date DATETIME NOT NULL,
    return_quantity INT NOT NULL,
    return_reason VARCHAR(100) NOT NULL,
    refund_amount DECIMAL(10,2) NOT NULL,
    return_status VARCHAR(30) NOT NULL,

    CONSTRAINT pk_returns
        PRIMARY KEY (return_id),

    CONSTRAINT fk_returns_order_items
        FOREIGN KEY (order_item_id)
        REFERENCES ORDER_ITEMS(order_item_id),

    CONSTRAINT uq_returns_order_item
        UNIQUE (order_item_id),

    CONSTRAINT chk_returns_quantity
        CHECK (return_quantity > 0),

    CONSTRAINT chk_returns_refund
        CHECK (refund_amount >= 0),

    CONSTRAINT chk_returns_reason
        CHECK (
            return_reason IN (
                'Damaged Product',
                'Defective Product',
                'Wrong Product',
                'Size or Fit Issue',
                'Quality Issue',
                'Customer Changed Mind',
                'Other'
            )
        ),

    CONSTRAINT chk_returns_status
        CHECK (
            return_status IN (
                'Requested',
                'Approved',
                'Rejected'
            )
        ),

    CONSTRAINT chk_returns_date
        CHECK (
            return_date BETWEEN '2020-01-01 00:00:00'
            AND '2023-09-30 23:59:59'
        )

) AUTO_INCREMENT = 900000;
