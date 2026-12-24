# Superstore Sales & Profitability Analysis (MySQL + Excel)

An end-to-end analysis of a retail company's sales data, covering raw CSV data, SQL data cleaning, business analysis, and an interactive Excel dashboard.

The objective is to identify where the business makes and loses money, understand sales trends, and provide actionable business recommendations.

---

## 📊 Dashboard

<!-- Add your dashboard screenshot here -->
![Superstore Dashboard](screenshots/dashboard.png)

---

## 🎯 Business Problem

Superstore sells Furniture, Office Supplies, and Technology products across four US regions. Although sales are growing, the overall profit margin is only **12.5%**.

Management wants to understand:

- Which products, states, and discount levels are reducing profitability?
- How are sales trending, and when is customer demand highest?
- How concentrated is revenue among customers?
- What business strategies can improve overall profitability?

---

## 📁 Dataset

| Attribute | Details |
|---|---|
| Source | Superstore Sales Dataset (Kaggle) |
| Size | 9,994 order lines, 21 columns |
| Period | January 2014 – December 2017 |
| Currency | USD |
| Contents | Orders, ship dates, customers, segments, geography, products, sales, quantity, discount, and profit |

---

## 🛠️ Tools & Technologies

**MySQL 8**
- Data loading and cleaning
- Common Table Expressions (CTEs)
- Window functions
- CASE statements
- Business analysis queries

**Microsoft Excel**
- Pivot Tables
- Excel formulas: SUMIFS, IFS, XLOOKUP, TEXT
- Interactive slicers
- Dashboard development
- Conditional formatting

---

## 🧹 Data Cleaning & Preparation (SQL)

Several data quality issues were identified and resolved during the preparation process.

| Problem Identified | Solution |
|---|---|
| Import wizard silently dropped 300 rows (9,694 of 9,994 loaded) | Reloaded using `LOAD DATA LOCAL INFILE` and verified 9,994 rows |
| Two mixed date formats (4,042 dates like 11-08-2016 and 5,952 like 4/15/2017) | Standardized using `CASE` and `STR_TO_DATE` |
| One duplicate order line with the same order and product but a different Row ID | Identified by grouping on business columns and removed |
| 11 product names containing quotes and commas that affected CSV export | Cleaned using `REPLACE` |
| File encoding was Latin-1 instead of UTF-8 | Loaded using `CHARACTER SET latin1` |

**Final cleaned dataset:** 9,993 rows.

### Date Standardization

```sql
CASE
    WHEN order_date LIKE '%/%'
        THEN STR_TO_DATE(order_date, '%m/%d/%Y')
    ELSE STR_TO_DATE(order_date, '%m-%d-%Y')
END AS order_date
```

**Additional calculated columns:**
- `days_to_ship`
- `profit_margin_pct`

Validation also confirmed that no orders were shipped before their order dates.

---

## 📈 Key Findings & Business Insights

### 1. Overall Business Performance

| KPI | Value |
|---|---:|
| Total Sales | $2,296,919 |
| Total Profit | $286,409 |
| Profit Margin | 12.5% |
| Total Orders | 5,009 |
| Total Customers | 793 |
| Average Order Value | $458.56 |

### 2. High Discounts Are the Biggest Profit Leak

Discounts above 20% significantly reduce profitability.

| Discount Band | Sales | Profit | Margin |
|---|---:|---:|---:|
| 0% | $1,087,908 | $320,988 | 29.5% |
| 1–10% | $54,369 | $9,029 | 16.6% |
| 11–20% | $792,153 | $91,756 | 11.6% |
| 21–30% | $102,945 | -$10,357 | -10.1% |
| 30%+ | $259,543 | -$125,007 | -48.2% |

**Key observations:**

- Items discounted 20% or less generated $421,773 in profit at a 21.8% margin.
- The 1,392 line items discounted above 20% (14% of all lines) generated a combined loss of $135,364.
- Approximately 96.8% of these heavily discounted items were individually unprofitable.

**Business implication:** High discounting is a major contributor to declining profitability and requires better pricing controls.

### 3. Loss-Making Product Sub-Categories

Three product sub-categories generated negative profits.

| Sub-Category | Profit |
|---|---:|
| Tables | -$17,725 |
| Bookcases | -$3,473 |
| Supplies | -$1,189 |

**Category-level profitability:**

| Category | Profit Margin |
|---|---:|
| Furniture | 2.5% |
| Technology | 17.4% |
| Office Supplies | 17.0% |

Furniture has significantly lower profitability compared with the other two categories.

### 4. State-Level Profitability

Out of 49 states, 10 reported negative profits.

The five largest loss-making states were:

| State | Profit |
|---|---:|
| Texas | -$25,729 |
| Ohio | -$16,959 |
| Pennsylvania | -$15,560 |
| Illinois | -$12,608 |
| North Carolina | -$7,491 |

These states require further investigation into discounting, shipping expenses, and product mix.

### 5. Regional Profitability

Profit margins vary significantly across the four regions.

| Region | Profit Margin |
|---|---:|
| West | 14.9% |
| East | 13.5% |
| South | 11.9% |
| Central | 7.9% |

The Central region has the lowest profitability, indicating an opportunity to review regional pricing and operating costs.

### 6. Sales Growth & Seasonality

Yearly sales performance shows an overall upward trend.

| Year | Sales | Approx. Profit |
|---|---:|---:|
| 2014 | $484K | $50K |
| 2015 | $471K | — |
| 2016 | $609K | — |
| 2017 | $733K | $93K |

**Key observations:**

- Sales increased significantly between 2015 and 2017.
- November, December, and September are the peak sales months.
- Business operations should account for seasonal demand fluctuations.

### 7. Customer Analysis

Customer analysis highlights a loyal customer base with some revenue concentration.

- The top 20% of customers contribute approximately 48% of total sales.
- Only 12 out of 793 customers placed a single order.
- Customer retention and loyalty programs could help strengthen revenue stability.

---

## 💡 Business Recommendations

Based on the analysis, the following actions could improve business profitability:

1. **Control Discounting:** Consider capping discounts at 20%, except for planned inventory clearance. Review the heavily discounted products responsible for significant losses.

2. **Review Product Profitability:** Reassess pricing and supplier costs for Tables, Bookcases, and Supplies. Consider reducing unnecessary discounts on these products.

3. **Investigate Loss-Making States:** Review Texas, Ohio, and Pennsylvania to identify problems related to discount practices, shipping costs, and product mix.

4. **Improve Seasonal Planning:** Plan inventory, staffing, and logistics ahead of the September–December peak season.

5. **Strengthen Customer Retention:** Introduce loyalty programs and targeted offers for high-value customers who contribute nearly half of the revenue.

---

## 📊 Excel Dashboard

The interactive Excel dashboard provides an overview of sales performance and profitability.

### Dashboard Components

**Five KPI Cards**
- Total Sales
- Total Profit
- Profit Margin
- Total Orders
- Total Customers

**Four Interactive Charts**
- Monthly Sales Trend
- Profit by Sub-Category
- Discount Band vs. Profit Margin
- Loss-Making States

**Interactive Slicers**

The dashboard includes slicers for:
- Year
- Region
- Segment
- Category

All slicers are connected to the dashboard charts for interactive filtering.

### Excel Analysis Sheet

The analysis sheet demonstrates the use of:

- `SUMIFS` for category-wise and region-wise calculations.
- `IFS` for identifying loss-making records.
- `XLOOKUP` for data retrieval.
- `TEXT` and `YEAR` for date-based analysis.
- Conditional formatting for highlighting important results.

---

## 💻 SQL Analysis Highlights

SQL was used to perform detailed business analysis and identify important trends.

The analysis includes:

- Overall business KPIs.
- Discount band classification using `CASE`.
- Shipping performance analysis.
- Loss-making states and products.
- Year-over-year sales growth using `LAG()`.
- Top products within each category using `DENSE_RANK()`.
- Customer Pareto analysis.
- Repeat versus one-time customer analysis.

### Example: Year-over-Year Monthly Sales Growth

```sql
WITH monthly AS (
    SELECT
        YEAR(order_date) AS yr,
        MONTH(order_date) AS mth,
        SUM(sales) AS sales
    FROM orders
    GROUP BY yr, mth
),
yoy AS (
    SELECT
        yr,
        mth,
        sales,
        LAG(sales, 12) OVER (
            ORDER BY yr, mth
        ) AS sales_last_year
    FROM monthly
)
SELECT
    yr,
    mth,
    ROUND(sales, 2) AS sales,
    ROUND(
        (sales - sales_last_year) /
        sales_last_year * 100,
        2
    ) AS yoy_growth_pct
FROM yoy
WHERE sales_last_year IS NOT NULL;
```

This query compares monthly sales with the corresponding month in the previous year to identify growth trends.

---

## 📂 Repository Structure

```text
superstore-sql-excel-analysis/
│
├── README.md
│
├── data/
│   └── superstore.csv
│
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_data_cleaning.sql
│   └── 03_analysis_queries.sql
│
├── excel/
│   └── Superstore_Dashboard.xlsx
│
└── screenshots/
    └── dashboard.png
```

---

## 🚀 How to Reproduce This Project

Follow these steps to reproduce the analysis:

1. Create the database and `superstore_raw` table using `sql/01_create_tables.sql`.

2. Load the CSV file using `LOAD DATA LOCAL INFILE`. Enable `local_infile` and verify that 9,994 rows are loaded.

3. Execute `sql/02_data_cleaning.sql` to standardize the data, create the clean orders table, and remove the duplicate record. The expected final row count is 9,993.

4. Run `sql/03_analysis_queries.sql` to perform the business analysis.

5. Open `excel/Superstore_Dashboard.xlsx` to explore the interactive dashboard.

---

## 🎓 Skills Demonstrated

- Data Cleaning and Data Validation
- MySQL and SQL Querying
- Joins, CTEs, and Window Functions
- CASE Statements and Business Logic
- Data Analysis and Business Intelligence
- Microsoft Excel
- Pivot Tables and Excel Formulas
- Interactive Dashboard Development
- Data Visualization
- Business Insights and Recommendations

---

## 👤 Author

**Bhawna Choudhary**

[Email](mailto:bhawna660@gmail.com)
