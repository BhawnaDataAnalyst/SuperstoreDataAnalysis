Superstore Sales & Profitability Analysis (MySQL + Excel)
An end-to-end analysis of a retail company's sales data: raw CSV to cleaned SQL tables, SQL analysis, and an interactive Excel dashboard. The goal is to find where the business makes and loses money, and to recommend what to change.

Dashboard

Business Problem
Superstore sells furniture, office supplies and technology across four US regions. Sales are growing, but profit margin is only 12.5%. Management wants to know:

Which products, states and discount levels are destroying profit?
How are sales trending, and when is demand highest?
How concentrated is revenue among customers?
Dataset
Source	Superstore Sales dataset (Kaggle)
Size	9,994 order lines, 21 columns
Period	January 2014 to December 2017
Currency	USD
Contents	Orders, ship dates, customers, segments, geography, products, sales, quantity, discount, profit
Tools Used
MySQL 8: data loading, cleaning and analysis (CTEs, window functions, CASE statements)
Excel: pivot tables, formulas (SUMIFS, IFS, XLOOKUP, TEXT), slicers, dashboard
Data Cleaning (SQL)
Problem found	How it was handled
Import wizard silently dropped 300 rows (9,694 of 9,994 loaded)	Reloaded with LOAD DATA LOCAL INFILE; verified 9,994 rows
Two mixed date formats (4,042 dates like 11-08-2016, 5,952 like 4/15/2017)	Standardized with a CASE on STR_TO_DATE; verified 0 orders ship before they were ordered
1 duplicate order line (same order and product, different Row ID)	Found by grouping on all business columns, removed; 9,993 rows remain
11 product names with quotes and commas that broke the CSV export	Cleaned with REPLACE
File encoding was Latin-1, not UTF-8	Loaded with CHARACTER SET latin1
Date standardization:

sql
CASE WHEN order_date LIKE '%/%' THEN STR_TO_DATE(order_date, '%m/%d/%Y')
     ELSE STR_TO_DATE(order_date, '%m-%d-%Y') END AS order_date
Derived columns added: days_to_ship, profit_margin_pct.

Key Findings
KPI	Value
Total sales	$2,296,919
Total profit	$286,409
Profit margin	12.5%
Orders / customers	5,009 / 793
Average order value	$458.56
1. Discounts above 20% are the biggest profit leak.

Discount	Sales	Profit	Margin
0%	$1,087,908	$320,988	29.5%
1-10%	$54,369	$9,029	16.6%
11-20%	$792,153	$91,756	11.6%
21-30%	$102,945	-$10,357	-10.1%
30%+	$259,543	-$125,007	-48.2%
Items discounted 20% or less earn $421,773 at a 21.8% margin. The 1,392 line items discounted above 20% (14% of all lines) lost $135,364 in total, and 96.8% of them were individually unprofitable.

2. Three sub-categories lose money: Tables (-$17,725), Bookcases (-$3,473) and Supplies (-$1,189). Furniture earns only a 2.5% margin, against 17.4% for Technology and 17.0% for Office Supplies.

3. Ten states are loss-making (out of 49), led by Texas (-$25,729), Ohio (-$16,959), Pennsylvania (-$15,560), Illinois (-$12,608) and North Carolina (-$7,491).

4. Regional margins differ widely: West 14.9%, East 13.5%, South 11.9%, Central 7.9%.

5. Sales are growing and seasonal. Yearly sales were $484K (2014), $471K (2015), $609K (2016) and $733K (2017), with profit rising from about $50K to $93K. November, December and September are the peak months.

6. Customer base is loyal but somewhat concentrated. The top 20% of customers drive 48% of sales, and only 12 of 793 customers ordered once.

Recommendations
Cap discounts at 20% unless stock is being cleared. Moving heavily discounted items to the 11-20% band would have turned $135K of losses into profit.
Review pricing and supplier costs for Tables, Bookcases and Supplies, or stop discounting them.
Investigate Texas, Ohio and Pennsylvania (discount practices, shipping costs, product mix), as they account for most state-level losses.
Plan inventory and staffing ahead of the Sep-Dec peak.
Launch a loyalty program for the top 20% of customers, who generate nearly half of revenue.
Excel Dashboard
5 KPI cards: sales, profit, margin, orders, customers
4 charts, each titled with its insight: monthly sales trend, profit by sub-category, discount band vs margin, loss-making states
Slicers for year, region, segment and category, connected to all charts
Analysis sheet showing formulas: SUMIFS (category x region), IFS (loss-making flag), XLOOKUP, TEXT/YEAR, plus conditional formatting
SQL Highlights
Queries cover KPIs, discount banding with CASE, shipping performance, loss-making states, year-over-year growth with LAG, top products per category with DENSE_RANK, customer Pareto analysis, and repeat vs one-time buyers.

sql
-- Year-over-year monthly sales growth
WITH monthly AS (
  SELECT YEAR(order_date) AS yr, MONTH(order_date) AS mth, SUM(sales) AS sales
  FROM orders GROUP BY yr, mth
),
yoy AS (
  SELECT yr, mth, sales, LAG(sales, 12) OVER (ORDER BY yr, mth) AS sales_last_year
  FROM monthly
)
SELECT yr, mth, ROUND(sales, 2) AS sales,
       ROUND((sales - sales_last_year) / sales_last_year * 100, 2) AS yoy_growth_pct
FROM yoy
WHERE sales_last_year IS NOT NULL;
Repository Structure
superstore-sql-excel-analysis/
├── README.md
├── data/
│   └── superstore.csv
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_data_cleaning.sql
│   └── 03_analysis_queries.sql
├── excel/
│   └── Superstore_Dashboard.xlsx
└── screenshots/
    └── dashboard.png
How to Reproduce
Create the database and superstore_raw table with sql/01_create_tables.sql.
Load the CSV with LOAD DATA LOCAL INFILE (enable local_infile) and confirm 9,994 rows.
Run sql/02_data_cleaning.sql to build the clean orders table and remove the duplicate (expect 9,993 rows).
Run sql/03_analysis_queries.sql.
Open excel/Superstore_Dashboard.xlsx to explore the dashboard.
Skills Demonstrated
Data cleaning and validation, SQL (joins, CTEs, window functions, CASE), pivot tables, Excel formulas, dashboard design, and turning data into business recommendations.

Author
Bhawna Choudhary 
bhawna660@gmail.com
