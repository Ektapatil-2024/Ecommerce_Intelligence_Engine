# E-Commerce Intelligence Engine

**End-to-End Data Engineering & Business Intelligence Project**

An end-to-end e-commerce analytics project built using Python, Microsoft SQL Server and Power BI to transform raw e-commerce data into business insights.

## Project Overview

This project uses the Brazilian E-Commerce Public Dataset by Olist to build a data pipeline and business intelligence solution.

The project covers data extraction, cleaning, transformation, SQL Server loading, dimensional modelling, business analysis and interactive Power BI reporting.

## Technology Stack

- **Python:** Pandas, NumPy, PyODBC, SQLAlchemy
- **Database:** Microsoft SQL Server
- **Query Language:** SQL
- **Business Intelligence:** Power BI
- **Data Processing:** ETL
- **Data Modelling:** Star Schema
- **Version Control:** Git & GitHub

## Project Architecture

```text
Olist CSV Dataset
       |
       v
Python ETL Pipeline
       |
       v
Data Cleaning & Validation
       |
       v
SQL Server Staging Tables
       |
       v
Dimensional Data Modelling
       |
       v
Fact & Dimension Tables
       |
       v
SQL Business Analysis
       |
       v
Power BI Dashboard
```

## Dataset Information

**Source:** Olist Brazilian E-Commerce Public Dataset

The project uses nine CSV datasets covering:

- Customers
- Orders
- Products
- Order Items
- Payments
- Reviews
- Sellers
- Geolocation
- Product Category Translation

The dataset contains approximately 100,000 orders and over 112,000 order items.

Raw CSV files are not included in this repository. Download the public dataset separately and place the files in the `Data` folder.

## Project Implementation

### 1. Python ETL Pipeline

Developed a Python ETL script (`Master_ETL.py`) to:

- Extract data from multiple CSV files.
- Clean and standardize data.
- Handle missing values and date columns.
- Load datasets into SQL Server staging tables.
- Validate loaded record counts against source records.

### 2. SQL Server Database Development

- Created staging tables for nine datasets.
- Built dimension tables for customers, products, sellers and dates.
- Created a fact table for order-item transactions.
- Implemented primary keys and foreign key relationships.
- Designed a Star Schema for analytical reporting.

### 3. SQL Business Analysis

Implemented analytical SQL queries using:

- Joins and aggregations
- Common Table Expressions (CTEs)
- Window functions
- LAG()
- RANK()
- Running totals
- Month-over-month revenue analysis
- Top-performing products and sellers

### 4. SQL Performance Optimization

Performed SQL query performance analysis using:

- SET STATISTICS IO
- SET STATISTICS TIME
- Execution plans
- Index analysis

### 5. Power BI Dashboard

Developed an interactive dashboard containing:

- Total Revenue
- Total Orders
- Total Products Sold
- Average Order Value
- Monthly Revenue Trend
- Top 10 Products by Revenue
- Top 10 Sellers by Revenue
- Customer Distribution by State

Interactive slicers:
- Year
- Product Category
- Customer State

## Key Business Results

| Metric | Result |
|---|---:|
| Total Orders | 98,666 |
| Total Order Items | 112,650 |
| Product Revenue | R$13,591,643.70 |
| Freight Value | R$2,251,909.54 |
| Total Revenue (Product + Freight) | R$15,843,553.24 |

*Revenue represents product price plus freight value from the order-item fact table.*

## Repository Structure

```text
Ecommerce_Intelligence_Engine/
│
├── Data/
│   └── (Download dataset separately)
│
├── Python/
│   └── Master_ETL.py
│
├── SQL/
│   ├── 01_data_quality_check.sql
│   ├── 02_data_quality.sql
│   ├── 03_create_dimensions.sql
│   ├── 04_create_fact_tables.sql
│   └── 05_business_analysis.sql
│
├── PowerBI/
│   └── Ecommerce_Intelligence_Engine.pbix
│
├── .gitignore
├── requirements.txt
└── README.md
```

## How to Run the Project

1. Download the Olist dataset.
2. Place the CSV files in the `Data` folder.
3. Configure your SQL Server connection in the Python ETL script.
4. Install the required Python dependencies.
5. Execute `Master_ETL.py`.
6. Run the SQL scripts in the correct sequence.
7. Open the Power BI `.pbix` file and configure the SQL Server connection.

## Skills Demonstrated

- Python Data Engineering
- ETL Pipeline Development
- Data Cleaning and Transformation
- SQL Server Database Management
- Star Schema Data Modelling
- Advanced SQL Analytics
- Query Performance Optimization
- Power BI Dashboard Development
- Business Intelligence and Data Visualization

## Project Status

Core ETL pipeline, SQL data modelling, business analysis, SQL optimization and Power BI dashboard development completed.

## Author

**Ekta Patil**

Data Analyst | Aspiring Data Engineer

Skills: Python | SQL | Power BI | ETL | Data Analytics | Business Intelligence
