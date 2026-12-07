# E-Commerce Customer Satisfaction Analysis

**SQL Server 2022 | T-SQL**

## Project Overview

How much can delivery delays damage the customer experience, and where do they have the greatest impact?

This project builds a Bronze-to-Gold SQL Server pipeline to clean and model the data, then analyze delivery delays and identify opportunities to improve customer satisfaction.

## At a Glance

| 62% vs 9% Low Rating | 33%                              | 8 → 38 days          |
| -------------------- | -------------------------------- | -------------------- |
| Late vs On-time      | Late orders share of low ratings | Carrier transit time |

## Dataset & Scope

| Orders | Order Items | Reviews |
| -----: | ----------: | ------: |
| 99,441 |     112,650 |  99,224 |

Brazilian e-commerce transactions covering 2016–2018. The analysis focuses on delivered orders with valid dates.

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

SP's low late-order rate and 8.3-day average delay made it a realistic benchmark for other states.

## Business Opportunities

| Recommended Action                                                                           | Potential Business Value                                                                                      |
| -------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| Prioritize post-handoff monitoring, early delay detection, and proactive customer updates.   | **28% reduction in low-rated orders overall** if late orders matched the 9% on-time benchmark.                |
| Use SP's performance as a benchmark to identify improvement opportunities in RJ, BA, and RS. | **35% reduction in late days (9,800 days)** if RJ, BA, and RS matched the average of 8.3 days per late order. |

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
- [Analysis Scripts](sql/05_analysis/) — The four SQL analysis files.
- [Validation Scripts](sql/04_validation/) — Silver and Gold validation checks.
- [Brazilian E-Commerce Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) [Kaggle].

## About the Author

**Youssef Hazem Youssef**

Data Analyst | Software Engineering Graduate

- **LinkedIn:** [View LinkedIn Profile](https://www.linkedin.com/in/youssef-hazem-youssef/)
- **Email:** youssef2598@gmail.com
