# Global Tech Layoffs: Data Cleaning & Exploratory Data Analysis (MySQL)

## Business Problem
Between 2020 and early 2023, technology companies worldwide underwent significant workforce reductions. Raw layoff records contain duplicate entries, inconsistent text formatting, incorrect date types, and missing values. This project cleans the raw dataset in MySQL using a non-destructive staging workflow and performs Exploratory Data Analysis (EDA) to uncover industry, geographic, and year-over-year layoff trends.

## Dataset & Attribution
- **Dataset:** `layoffs.csv` (2,361 raw records covering global layoffs from March 2020 to March 2023)
- **Source / Reference:** Publicly available dataset via [AlexTheAnalyst/MySQL-YouTube-Series](https://github.com/AlexTheAnalyst/MySQL-YouTube-Series/blob/main/layoffs.csv). All cleaning scripts, exploratory queries, and business insights in this repository were independently implemented and documented.

## Tools & SQL Concepts Used
- **Database:** MySQL (MySQL Workbench)
- **Data Cleaning:** Staging tables, `ROW_NUMBER()` deduplication, `TRIM()`, `STR_TO_DATE()`, Self-Joins for null imputation, `ALTER TABLE`
- **EDA:** Aggregations (`SUM`, `MAX`, `MIN`), `GROUP BY`, Common Table Expressions (CTEs), Window Functions (`SUM() OVER`, `DENSE_RANK()`)

## Project Structure
```text
global-tech-layoffs-sql/
├── data/
│   └── layoffs.csv            # Raw dataset
├── sql/
│   ├── 01_data_cleaning.sql   # Staging, deduplication, standardization & null handling
│   └── 02_eda_analysis.sql    # Business questions & trend analysis
└── README.md
```
## License
This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
