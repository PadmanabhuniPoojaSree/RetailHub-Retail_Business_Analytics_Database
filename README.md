# RetailHub – Retail Business Analytics Database

A SQL-based retail business analytics project built using **MySQL** to design a relational database, maintain retail operational data, validate business rules, and generate insights into sales, customers, orders, inventory, payments, and product returns.

## Tech Stack and Requirements

- **Database:** MySQL 8.0.16 or later (required for enforced CHECK constraints, Common Table Expressions, and window functions)
- **Tools:** MySQL Workbench or any MySQL-compatible SQL client
- **Language:** SQL

## Project Overview

RetailHub is a fictional retail company operating multiple physical stores across different cities in India.

This project focuses on designing and developing a relational database to manage the company's retail operations and using SQL to analyse its business performance.

The database captures information about customers, stores, product categories, products, orders, order details, inventory, payments, and product returns.

## Project Objectives

- Design a relational database for a multi-store retail business.
- Establish relationships between business entities using primary keys and foreign keys.
- Apply constraints to maintain data integrity.
- Validate data against structural and cross-table business rules.
- Create reusable SQL views to simplify analytical queries.
- Perform business analysis using SQL queries.
- Generate insights into retail operations and business performance.

## ER Diagram

![RetailHub ER Diagram](Images/RetailHub_ER_Diagram.svg)

## Database Overview

The RetailHub database consists of **9 relational tables** containing a total of **619 records**.

| Table | Records | Description |
|---|---:|---|
| CUSTOMERS | 60 | Customer information and registration details |
| CATEGORIES | 8 | Product category information |
| PRODUCTS | 40 | Product details, prices, and category references |
| STORES | 6 | Store information and operational status |
| ORDERS | 100 | Customer orders and order statuses |
| ORDER_ITEMS | 170 | Individual products associated with orders |
| INVENTORY | 120 | Product stock quantities across stores |
| PAYMENTS | 105 | Payment transactions and statuses |
| RETURNS | 10 | Product return requests and refunds |
| **Total** | **619** | |

### Dataset Characteristics

- Six physical stores across Hyderabad, Bengaluru, Chennai, Vijayawada, Pune, and Kochi.
- Eight product categories and 40 products.
- 100 customer orders containing 170 order-item records.
- Inventory maintained across 120 store-product combinations.
- Payment records covering successful, failed, and pending transactions.
- Return records covering requested, approved, and rejected statuses.
- Historical retail operations covering 2020 to September 2023.

## Database Schema

The database is designed using nine relational tables connected through primary key and foreign key relationships.

| Table | Key Relationships |
|---|---|
| CUSTOMERS | Referenced by ORDERS |
| STORES | Referenced by ORDERS and INVENTORY |
| CATEGORIES | Referenced by PRODUCTS |
| PRODUCTS | References CATEGORIES; referenced by ORDER_ITEMS and INVENTORY |
| ORDERS | References CUSTOMERS and STORES |
| ORDER_ITEMS | References ORDERS and PRODUCTS |
| INVENTORY | References STORES and PRODUCTS |
| PAYMENTS | References ORDERS |
| RETURNS | References ORDER_ITEMS |

The schema uses primary keys, foreign keys, unique constraints, check constraints, NOT NULL constraints, and default values wherever applicable.

An order item can be associated with at most one return record in this database.

## Analytical SQL Views

Five SQL views were created to simplify repeated analysis and combine information from multiple tables.

| View | Purpose |
|---|---|
| `vw_order_details` | Combines order, customer, store, product, category, and order-item information |
| `vw_sales_summary` | Provides gross sales, discounts, and net sales at the order-item level |
| `vw_order_payment_summary` | Summarises order totals, payment collections, and outstanding balances |
| `vw_returns_summary` | Combines return details with related order, customer, store, and product information |
| `vw_inventory_status` | Classifies inventory based on store status, product status, and stock availability |

## Data Validation

Database-wide validation queries were developed and executed to check data consistency and adherence to business rules.

The validation process covers:

- Referential integrity across related tables.
- Customer registration dates against order dates.
- Store operating periods against order dates.
- Product creation dates against order dates.
- Inventory consistency for inactive stores and products.
- Payment consistency, including successful payment totals, failed transactions and retries, and pending transactions.
- Return quantities, dates, statuses, and refund amounts.
- Order-item quantities, catalogue prices, and discount limits.
- Inventory status classifications.
- Order statuses against return records.

Cross-table business rules were checked through validation queries in addition to the constraints defined in the database schema.

## Business Analysis Using SQL

A collection of **48 SQL queries** was developed to answer business questions across different operational areas.

| Analysis Category | Key Business Questions |
|---|---|
| Sales Analysis | Monthly and yearly sales trends, product and category performance, store-wise sales, sales contribution, and discount analysis |
| Order Analysis | Order status distribution, monthly order volume, average products per order, and highest-value orders |
| Customer Analysis | Top customers, customer distribution by city, repeat customers, and purchase frequency |
| Payment Analysis | Payment position, successful collections, outstanding balances, payment method performance, and failed payment retries |
| Returns and Refund Analysis | Return status distribution, return reasons, product-wise refunds, store-wise refunds, and monthly refund trends |
| Inventory Analysis | Inventory status distribution, products requiring restocking, and stock availability across active stores |
| Advanced Business Analysis | Product and store rankings, cumulative sales, month-over-month growth, customer contribution, return rates, and historical store performance |

The queries apply SQL joins, aggregations, subqueries, Common Table Expressions (CTEs), recursive CTEs, window functions, and date-based calculations.

### Sample Outputs

**Query C – Store-wise sales performance**

![Sample query output 1](Images/Sample_Output_1.png)

**Query S – Overall payment position distribution**

![Sample query output 2](Images/Sample_Output_2.png)

**Query AD - Inventory status distribution**

![Sample query output 3](Images/Sample_Output_3.png)

**Query AL - Month-over-month sales growth**

![Sample query output 4](Images/Sample_Output_4.png)

**Query AP. Store-wise sales after approved refunds**

![Sample query output 5](Images/Sample_Output_5.png)


## Key Business Findings

The following findings were obtained from the completed SQL analysis.

### Overall Sales Performance

| Metric | Value |
|---|---:|
| Total Orders | 100 |
| Total Original Sales | ₹6,19,512.65 |
| Approved Refunds | ₹6,354.10 |
| Sales After Approved Refunds | ₹6,13,158.55 |

*Sales after approved refunds are calculated by subtracting approved refund amounts from original sales. This is an analytical measure and should not be interpreted as accounting revenue or profit.*

### Store-Wise Performance

- Kochi Central recorded the highest original sales of ₹1,59,162.45.
- Pune Market followed with ₹1,58,125.00.
- Kochi and Pune together contributed approximately 51.22% of total original sales.

### Payment Analysis

| Metric | Value |
|---|---:|
| Total Payment Transactions | 105 |
| Successful Transactions | 95 |
| Failed Transactions | 5 |
| Pending Transactions | 5 |
| Successful Payment Collections | ₹5,95,244.30 |

The analysis identified 92 fully paid orders, 3 partially paid orders, and 5 unpaid orders.

### Returns Analysis

| Return Status | Records |
|---|---:|
| Approved | 6 |
| Requested | 2 |
| Rejected | 2 |
| **Total** | **10** |

The total approved refund amount was ₹6,354.10.

### Inventory Analysis

| Inventory Classification | Records |
|---|---:|
| Inactive Store | 25 |
| Inactive Product | 16 |
| Out of Stock | 15 |
| Low Stock | 24 |
| In Stock | 40 |
| **Total** | **120** |

The inventory analysis helps distinguish inactive inventory from active stock concerns that may require replenishment.

## SQL Concepts Applied

The project involved applying the following SQL concepts:

**Database Design and Data Integrity**
- CREATE DATABASE and CREATE TABLE
- Primary keys and foreign keys
- UNIQUE and CHECK constraints
- NOT NULL and DEFAULT constraints
- ALTER TABLE

**Data Manipulation**
- INSERT
- UPDATE

**Data Retrieval and Analysis**
- SELECT, WHERE, ORDER BY
- GROUP BY and HAVING
- Aggregate functions
- DISTINCT and CASE expressions

**Relational Data Analysis**
- INNER JOIN and LEFT JOIN
- Multiple-table joins
- Subqueries
- Common Table Expressions (CTEs)

**Advanced SQL**
- Window functions
- RANK and DENSE_RANK
- LAG
- Aggregate window functions
- Recursive CTEs
- Date and string functions
- Conditional calculations
- NULL handling
- Views

## Project Structure

```
RetailHub-Retail_Business_Analytics_Database/
├── README.md
├── SQL/
│   ├── 01_Database_Schema.sql
│   ├── 02_Data_Inserts.sql
│   ├── 03_Analytical_SQL_views.sql
│   ├── 04_Database_Wide_Validation.sql
│   └── 05_Business_Analytical_queries.sql
├── Documents/
│   └── RetailHub_Documentation.docx
└── Images/
    ├── RetailHub_ER_Diagram.svg
    ├── Sample_Output_1.png
    ├── Sample_Output_2.png
    ├── Sample_Output_3.png
    ├── Sample_Output_4.png
    └── Sample_Output_5.png
```

| File | Description |
|---|---|
| [`SQL/01_Database_Schema.sql`](SQL/01_Database_Schema.sql) | Creates the database and the nine tables |
| [`SQL/02_Data_Inserts.sql`](SQL/02_Data_Inserts.sql) | Inserts the complete dataset (619 records) |
| [`SQL/03_Analytical_SQL_views.sql`](SQL/03_Analytical_SQL_views.sql) | Creates the five analytical SQL views |
| [`SQL/04_Database_Wide_Validation.sql`](SQL/04_Database_Wide_Validation.sql) | Database-wide data validation queries |
| [`SQL/05_Business_Analytical_queries.sql`](SQL/05_Business_Analytical_queries.sql) | The 48 business analysis queries |
| [`Documents/RetailHub_Documentation.docx`](Documents/RetailHub_Documentation.docx) | Detailed project documentation |

## How to Run the Project

1. Install MySQL 8.0.16 or later and open MySQL Workbench or another MySQL-compatible SQL client.
2. Execute `01_Database_Schema.sql` to create the database and tables. If a `RetailHub` database already exists, run `DROP DATABASE RetailHub;` first.
3. Execute `02_Data_Inserts.sql` to load the dataset.
4. Execute `03_Analytical_SQL_views.sql` to create the analytical views.
5. Execute `04_Database_Wide_Validation.sql` to run the validation checks.
6. Execute `05_Business_Analytical_queries.sql` to explore the business analysis queries.

The dataset is provided as plain INSERT statements, so every load produces identical data and the figures in this README can be reproduced.

Make sure the database and its data are created successfully before executing the analytical views and queries.

## Conclusion

The RetailHub project demonstrates the design and development of a relational database for a fictional multi-store retail business and the application of SQL to analyse its operational data.

With nine relational tables, 619 records, five analytical views, database-wide validation, and 48 business analysis queries, the project explores retail operations across sales, customers, orders, products, stores, inventory, payments, and returns.

It demonstrates practical SQL application in relational database design, data integrity, validation, and business analysis.

## Author

**Pooja Sree Padmanabhuni**

- GitHub: [PadmanabhuniPoojaSree](https://github.com/PadmanabhuniPoojaSree)
- LinkedIn: [PoojaSreeP](https://www.linkedin.com/in/pooja-sree-p-88134624b/)
