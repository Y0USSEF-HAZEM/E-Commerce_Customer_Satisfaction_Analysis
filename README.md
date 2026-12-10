# E-Commerce Customer Satisfaction Analysis

**SQL Server 2022 | T-SQL**

## Project Overview

How can delivery delays be reduced to improve customer satisfaction?

This project follows the Medallion Architecture (Bronze → Silver → Gold) to clean and model the data, analyze delivery delays, and identify opportunities to improve customer satisfaction.

## At a Glance

| **62% vs 9%**                | **33%**          | **5×**               | **35%**                      |
| ---------------------------- | ---------------- | -------------------- | ---------------------------- |
| Low-Ratings: Late vs On-Time | Late Low Ratings | Carrier Transit Time | Potential Late-Day Reduction |

## Dataset & Scope

| Orders | Order Items | Reviews |
| -----: | ----------: | ------: |
| 99,441 |     112,650 |  99,224 |

E-commerce transactions covering 2016–2018. The analysis focuses on delivered orders with valid dates.

## Data Architecture

The project follows the medallion architecture (Bronze → Silver → Gold), supported by validation and analysis scripts.

### Data Flow

![Data Flow Diagram](docs/diagrams/data_flow.png)

### Data Model

The Gold layer contains five analytical views:

| Dimensions              | Fact Views         |
| ----------------------- | ------------------ |
| `dim_customer_location` | `fact_orders`      |
| `dim_products`          | `fact_order_items` |
| `dim_sellers`           |                    |

![Gold Data Model](docs/diagrams/data_model.png)

## Technical Approach

| Layer          | Purpose                                                                            |
| -------------- | ---------------------------------------------------------------------------------- |
| **Bronze**     | Loads source CSV files into raw tables.                                            |
| **Silver**     | Cleans, standardizes, and prepares data for analysis.                              |
| **Gold**       | Builds dimension and fact views for analytical queries.                            |
| **Analysis**   | Uses SQL queries to investigate delivery, customer ratings, and regional exposure. |
| **Validation** | Checks data quality and consistency across Silver and Gold layers.                 |

## Investigations & Decisions

| Area                 | Decision                                                                                         |
| :------------------- | :----------------------------------------------------------------------------------------------- |
| **Timestamps**       | Set **1,382** inconsistent carrier-handoff timestamps to `NULL` for valid delivery calculations. |
| **Seller Locations** | Standardized city names, reducing distinct cities from **611 to 560**.                           |
| **Review Modeling**  | Aggregated reviews per order before joining to prevent duplicate rows.                           |

## Key Insights

### 1. Delivery Delays Were a Major Customer Experience Risk

| Delivery Performance | Low-Rating Rate |
| -------------------- | --------------: |
| On-time / Early      |              9% |
| Late                 |         **62%** |

Late orders made up just **7% of eligible orders**, but accounted for **33% of all low-rated orders**.

**Where Most Delays Happened:**

| Delivery Stage  | On-time / Early | 8+ Days Late |
| --------------- | --------------: | -----------: |
| Seller Handling |          3 days |       6 days |
| Carrier Transit |          8 days |  **38 days** |

Carrier Transit is nearly **5× as long** in the 8+ days late group, pointing to post-handoff delays as the main bottleneck.

### 2. Delivery Delay Exposure Was Concentrated in Five States

Five out of 27 states (**RJ, SP, BA, MG, and RS**) accounted for:

- **70%** of late orders.
- **74%** of all low-rated orders.

Local sellers supplied 2%–13% of order items across the four priority states outside SP, compared with 76% in SP. Three of those states had only 2%–8% coverage.

Across RJ, BA, and RS, late orders averaged 13 days of delay per order, compared with 8.3 days in SP.

## Business Opportunities

| Recommended Action                                                                               | Potential Business Value                                                                           |
| ------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------- |
| Prioritize early delay detection, post-handoff monitoring, and proactive customer communication. | **28% fewer low-rated orders** if late orders matched the 9% on-time/early benchmark.              |
| Strengthen local seller coverage in RJ, BA, and RS to reduce dependence on cross-state sellers.  | **35% fewer late days (9,800 days)** if RJ, BA, and RS matched SP’s 8.3 days delay per late order. |

## How to Run

**Requirements:** SQL Server 2022, SSMS, and the seven source CSV files.

### Execution Order

1. Run `data_pipeline/init_database.sql`.
2. Run `data_pipeline/01_bronze/01_create_bronze_tables.sql`.
3. Save the CSV files locally, update `data_pipeline/01_bronze/02_load_bronze.sql` path, and execute it.
4. Run the Silver load script in `data_pipeline/02_silver/00_load_silver.sql`.
5. Run the Gold view creation script in `data_pipeline/03_gold/00_load_gold.sql`.
6. Run the validation scripts in `validation/`.
7. Execute the analysis queries in `analysis/`.

**Note:** The SQL Server service account must have read access to the folder containing the CSV files.

## Project Documentation & Dataset Source

- [Data Dictionary](docs/data_dictionary.md) — Gold views and column definitions.
- [Metric Definitions](docs/metric_definitions.md) — Metric calculations and analytical rules.
- [Analysis Scripts](analysis/) — The five SQL analysis files.
- [Validation Scripts](validation/) — Silver and Gold validation checks.
- [Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) [Kaggle].

## About the Author

**Youssef Hazem Youssef**

Data Analyst | Software Engineering Graduate

- **LinkedIn:** [View LinkedIn Profile](https://www.linkedin.com/in/youssef-hazem-youssef/)
- **Email:** youssef2598@gmail.com
