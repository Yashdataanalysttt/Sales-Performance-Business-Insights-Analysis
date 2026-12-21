CREATE DATABASE sales_analysis;
USE sales_analysis;

CREATE TABLE sales_data (
	Product_ID INT,
	Sale_Date DATE,
	Sales_Rep VARCHAR(50),
    Region VARCHAR(50),
    Sales_Amount DECIMAL(12,2),
    Quantity_Sold INT,
    Product_Category VARCHAR(50),
    Unit_Cost DECIMAL(12,2),
    Unit_Price DECIMAL(12,2),
    Customer_Type VARCHAR(50),
    Discount DECIMAL(5,2),
    Payment_Method VARCHAR(50),
    Sales_Channel VARCHAR(50),
    Region_and_Sales_Rep VARCHAR(100)
);

USE sales_analysis;

SELECT COUNT(*) AS total_records
FROM sales_clean;

SELECT *
FROM sales_clean
LIMIT 10;

SET SQL_SAFE_UPDATES = 0;

-- for 14-12-2026
UPDATE sales_analysis.sales_clean SET Sale_Date = STR_TO_DATE(Sale_Date, '%d-%m-%Y');

## Total Revenue & Quantity 
SELECT
    SUM(Sales_Amount) AS total_revenue,
    SUM(Quantity_Sold) AS total_quantity,
    AVG(Sales_Amount) AS average_sales_amount
FROM sales_clean;

## Checking Missing values;
SELECT
    SUM(Product_ID IS NULL) AS missing_product_id,
    SUM(Sale_Date IS NULL) AS missing_sale_date,
    SUM(Sales_Rep IS NULL) AS missing_sales_rep,
    SUM(Region IS NULL) AS missing_region,
    SUM(Sales_Amount IS NULL) AS missing_sales_amount,
    SUM(Quantity_Sold IS NULL) AS missing_quantity,
    SUM(Product_Category IS NULL) AS missing_category
FROM sales_clean;
Ans: 0

## DATA Range 
SELECT
    MIN(Sale_Date) AS first_sale_date,
    MAX(Sale_Date) AS last_sale_date
FROM sales_clean;
- First date: 2023-01-01
- Last date: 2024-01-01

## Checking available categories and regions
SELECT DISTINCT Product_Category
FROM sales_clean;

SELECT DISTINCT Region
FROM sales_clean;

SELECT DISTINCT Sales_Channel
FROM sales_clean;
Validation completed;


## Next Step Business Analysis;
#1. Product Category Revenue;

select Product_Category, 
sum(sales_Amount) as total_revenue
from sales_clean
group by Product_Category
order by total_revenue Desc;



## 2.Revenue contribution percentage 
SELECT
    Product_Category,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        (SELECT SUM(Sales_Amount) FROM sales_clean),
        2
    ) AS Revenue_Contribution
FROM sales_clean
GROUP BY Product_Category
ORDER BY Total_Revenue DESC;
## Business insights:
- Clothing is the highest revenue-generating category.
- Food generates the lowest revenue.
- Revenue is relatively evenly distributed across all four categories.
- No single category contributes more than 27% of total revenue.
Business recommendation: Investigate the product-level performance within Clothing and Food to identify opportunities for improving revenue.



## 3.Regional Performance Analysis
SELECT
  Region,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        (SELECT SUM(Sales_Amount) FROM sales_clean),
        2
    ) AS Revenue_Contribution
FROM sales_clean
GROUP BY Region
ORDER BY Total_Revenue DESC;

## Business insights
- North: Highest-performing region, contributing 27.29% of revenue.
- South: Lowest-performing region, contributing 23%.
- North generates approximately 215,362 more revenue than South.
- The revenue contribution is relatively balanced across all four regions.

Business recommendation:
Investigate why South is underperforming. Compare its product-category mix, 
sales representative performance and sales channels with North. 
Use those findings to identify practical improvement opportunities.
Remember, lower revenue alone does not prove poor sales performance; 
we need more context before identifying the cause.


## 4. Sales Representative Performance Analysis
SELECT
    Sales_Rep,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    SUM(Quantity_Sold) AS Total_Quantity
FROM sales_clean
GROUP BY Sales_Rep
ORDER BY Total_Revenue DESC;

## Business insights
Top performer: David
- Highest revenue: 1,141,737.36
- Highest quantity sold: 6,042
- Leads the team in both measures.
Interesting finding: Eve
- Revenue: 970,183.99
- Quantity: 5,287
- Eve sells more units than Bob, despite generating lower total revenue.
This is worth investigating at the product and transaction level.

Improvement opportunity: Charlie
- Lowest revenue: 860,811.48
- Lowest quantity: 4,217
Business recommendations
1. Study David's product mix and sales approach.
2. Investigate why Eve's quantity is relatively high but revenue is lower.
3. Review Charlie's sales patterns and identify areas where training or support could help.
These are investigation opportunities, not conclusions about individual productivity.

## 5. Revenue contribution by sales representative
SELECT
    Sales_Rep,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        (SELECT SUM(Sales_Amount) FROM sales_clean),
        2
    ) AS Revenue_Contribution
FROM sales_clean
GROUP BY Sales_Rep
ORDER BY Total_Revenue DESC;

Business insights:
- David contributes the highest share of revenue at 22.75%.
- Charlie contributes the lowest share at 17.15%.
- David and Bob together contribute 44.29% of total revenue.
- Eve and Alice have very similar revenue contributions.
Business recommendation: Compare product mix, average sales value and regional assignments before deciding how to improve individual performance.

USE sales_analysis;


## 6. Monthly Sales Trend Analysis

SELECT
    YEAR(Sale_Date) AS Sales_Year,
    MONTH(Sale_Date) AS Sales_Month,
    MONTHNAME(Sale_Date) AS Month_Name,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue
FROM sales_clean
GROUP BY
    YEAR(Sale_Date),
    MONTH(Sale_Date),
    MONTHNAME(Sale_Date)
ORDER BY
    Sales_Year,
    Sales_Month;
    
Business insight: January 2023 generated the highest revenue among the complete months, 
while September 2023 generated the lowest.



## 7. Month-over-Month (MoM) Revenue Growth

WITH monthly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date)
),

revenue_comparison AS (
    SELECT
        Sales_Year,
        Sales_Month,
        Total_Revenue,
        LAG(Total_Revenue) OVER (
            ORDER BY Sales_Year, Sales_Month
        ) AS Previous_Month_Revenue
    FROM monthly_sales
)

SELECT
    Sales_Year,
    Sales_Month,
    ROUND(Total_Revenue, 2) AS Current_Revenue,
    ROUND(Previous_Month_Revenue, 2) AS Previous_Revenue,
    ROUND(
        (Total_Revenue - Previous_Month_Revenue)
        * 100.0 / Previous_Month_Revenue,
        2
    ) AS MoM_Growth_Percentage
FROM revenue_comparison
ORDER BY Sales_Year, Sales_Month;

Business insights
- October 2023 had the strongest positive monthly growth (+25.16%).
- September experienced a significant decline (-17%).
- November maintained positive growth (+1.54%).
- December experienced a 16.01% decline.
Business solution: Investigate the products, 
regions and sales channels responsible for October's growth. 
Compare September and December to identify potential improvement opportunities.


## 8. Customer Type Analysis

SELECT
    Customer_Type,
    COUNT(*) AS Total_Sales_Records,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record,
    SUM(Quantity_Sold) AS Total_Quantity,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        (SELECT SUM(Sales_Amount) FROM sales_clean),
        2
    ) AS Revenue_Contribution_Percentage
FROM sales_clean
GROUP BY Customer_Type
ORDER BY Total_Revenue DESC;

Key business insights
- Returning transactions generated slightly more revenue.
- New customer transactions had a higher total quantity sold.
- Average revenue per Returning transaction was slightly higher.
- Revenue contribution is almost equally split between both groups.
Business interpretation: Returning transactions have a slightly higher average revenue, 
which may indicate an opportunity to encourage repeat purchases. 
However, we cannot measure actual customer retention without a unique Customer ID.
)




## 9. Sales Channel Analysis

SELECT
    Sales_Channel,
    COUNT(*) AS Total_Sales_Records,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record,
    SUM(Quantity_Sold) AS Total_Quantity,
    ROUND(
        SUM(Sales_Amount) * 100.0 /
        (SELECT SUM(Sales_Amount) FROM sales_clean),
        2
    ) AS Revenue_Contribution_Percentage
FROM sales_clean
GROUP BY Sales_Channel
ORDER BY Total_Revenue DESC; *//


## 10.Discount Impact Analysis

SELECT
    CASE
        WHEN Discount <= 10 THEN '0%-10%'
        WHEN Discount <= 20 THEN '>10%-20%'
        WHEN Discount <= 30 THEN '>20%-30%'
        ELSE 'Check Discount'
    END AS Discount_Band,

    COUNT(*) AS Total_Sales_Records,

    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,

    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record,

    SUM(Quantity_Sold) AS Total_Quantity,

    ROUND(AVG(Discount) * 100, 2) AS Average_Discount_Percentage

FROM sales_clean

GROUP BY Discount_Band

ORDER BY MIN(Discount);

Discount Impact Analysis
Metric							Best-performing band
Total revenue					>20%–30%
Average revenue per record 		>20%–30%
Total quantity sold			 	 0%–10%
Number of sales records			 0%–10%

Insight 1: Higher discount band generates the highest revenue.

The 20%–30% discount group generated ₹1,752,450.74, approximately 34.91% of total revenue.

Insight 2: Higher discounts have a higher average revenue per record.
- 0%–10%: 4,948.74
- 10%–20%: 4,966.84
- 20%–30%: 5,139.15
Insight 3: Lower discounts generated the highest quantity.

The 0%–10% group sold 9,125 units, compared with 8,654 units in the highest discount group.

Business recommendation: Investigate whether higher discounts are being applied to higher-value products or larger transactions. 
Don't automatically increase discounts just because the highest discount group generated more revenue.

One important correction: your average discount column shows 531.71, 1562.78 and 2507.04. 
These are not percentages; they appear to be sums or another incorrectly formatted calculation. 
The query uses AVG(Discount), so please check the actual output column formatting. 
The expected averages should be around 5.32%, 15.63%, and 25.07%.))


## 11. Product Category Performance Across Regions

SELECT
    Region,
    Product_Category,
    COUNT(*) AS Total_Sales_Records,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    SUM(Quantity_Sold) AS Total_Quantity,
    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record
FROM sales_clean
GROUP BY
    Region,
    Product_Category
ORDER BY
    Region,
    Total_Revenue DESC;

Key Finding
1. North – Furniture: Highest regional category revenue across all 16 combinations, generating 394,983.35.
2. East – Clothing: Clothing is the strongest category, with 356,670.40.
3. South – Food: Food leads the region with 301,187.51.
4. West – Food: Food generates the highest revenue at 315,735.51.
5. West – Furniture: Has the lowest average revenue per record (4,499.95), suggesting we should investigate its transaction or product mix.

Business recommendations :
Findings												Recommended actions
North Furniture performs strongly						Maintain inventory and explore expansion opportunities.
East Clothing leads										Investigate successful products and replicate the strategy.
Food performs strongly in South and West				Review regional demand and inventory planning.
West Furniture has low average revenue per record		Investigate product mix, pricing and discount patterns.

These are hypotheses to investigate, not proof of what caused the performance differences.

## 12. Ranking Categories Within Each Region

WITH category_region_sales AS (
    SELECT
        Region,
        Product_Category,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY
        Region,
        Product_Category
)
SELECT
    Region,
    Product_Category,
    ROUND(Total_Revenue, 2) AS Total_Revenue,

    RANK() OVER (
        PARTITION BY Region
        ORDER BY Total_Revenue DESC
    ) AS Category_Rank

FROM category_region_sales

ORDER BY
    Region,
    Category_Rank;
    
    
## 13. Running Total (Cumulative Revenue) Analysis.

USE sales_analysis;

WITH monthly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Monthly_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date)
)

SELECT
    Sales_Year,
    Sales_Month,
    ROUND(Monthly_Revenue, 2) AS Monthly_Revenue,

    ROUND(
        SUM(Monthly_Revenue) OVER (
            ORDER BY Sales_Year, Sales_Month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS Cumulative_Revenue

FROM monthly_sales
ORDER BY Sales_Year, Sales_Month;

findings
Question										Your result
Cumulative revenue at December 2023				4,999,937.22
January 2024 revenue							19,328.01
Final cumulative revenue						5,019,265.23

Your final cumulative revenue matches the overall revenue from our earlier analysis.

Business interpretation
- Revenue accumulated steadily throughout the dataset.
- By December 2023, the business had generated approximately 4.999 million in revenue.
- January 2024 added another 19,328.01.
- The final cumulative revenue reached 5,019,265.23.


## 14. Moving Average Analysis

WITH monthly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Monthly_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date)
)

SELECT
    Sales_Year,
    Sales_Month,

    ROUND(Monthly_Revenue, 2) AS Monthly_Revenue,

    ROUND(
        AVG(Monthly_Revenue) OVER (
            ORDER BY Sales_Year, Sales_Month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS Three_Month_Moving_Average

FROM monthly_sales
ORDER BY Sales_Year, Sales_Month;

January 2024's moving average falls to 293,151.50 because January has only 19,328.01 in recorded revenue. Remember, this is a partial month.
moving average for March 2023 - 415883.50
highest three-month moving average - December 2023 — 440,168.42.
average make the trend easier to understand? - Yes. It smooths individual monthly fluctuations and helps identify the underlying revenue trend.


## 15. Month-over-Month Revenue Growth

WITH monthly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Monthly_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date)
),

revenue_analysis AS (
    SELECT
        Sales_Year,
        Sales_Month,
        Monthly_Revenue,

        LAG(Monthly_Revenue) OVER (
            ORDER BY Sales_Year, Sales_Month
        ) AS Previous_Month_Revenue

    FROM monthly_sales
)

SELECT
    Sales_Year,
    Sales_Month,

    ROUND(Monthly_Revenue, 2) AS Current_Revenue,

    ROUND(Previous_Month_Revenue, 2) AS Previous_Revenue,

    ROUND(
        Monthly_Revenue - Previous_Month_Revenue,
        2
    ) AS Revenue_Difference,

    ROUND(
        (Monthly_Revenue - Previous_Month_Revenue)
        * 100.0 / Previous_Month_Revenue,
        2
    ) AS MoM_Growth_Percentage

FROM revenue_analysis
ORDER BY Sales_Year, Sales_Month;

-- Findings 
highest positive revenue difference - October 2023: +92,541.18
largest negative revenue difference - January 2024: −373,315.57
revenue difference in October 2023  - 460378.78-367837.60 = 92541.18



## 16. Quarterly Revenue Analysis

WITH quarterly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        QUARTER(Sale_Date) AS Sales_Quarter,

        SUM(Sales_Amount) AS Total_Revenue,
        SUM(Quantity_Sold) AS Total_Quantity,
        COUNT(*) AS Total_Sales_Records

    FROM sales_clean

    GROUP BY
        YEAR(Sale_Date),
        QUARTER(Sale_Date)
)

SELECT
    Sales_Year,
    Sales_Quarter,

    ROUND(Total_Revenue, 2) AS Total_Revenue,

    Total_Quantity,

    Total_Sales_Records,

    ROUND(
        Total_Revenue / Total_Sales_Records,
        2
    ) AS Avg_Revenue_Per_Record,

    ROUND(
        Total_Revenue * 100.0 /
        (SELECT SUM(Sales_Amount) FROM sales_clean),
        2
    ) AS Revenue_Contribution_Percentage

FROM quarterly_sales

ORDER BY Sales_Year, Sales_Quarter;

-- Findings
quarter generated the highest revenue - Q4 2023 — 1,320,505.26 (26.31% of total revenue).
quarter generated the lowest revenue in 2023?  - Q3 2023 — 1,185,251.76.
percentage of total revenue came from Q4 2023? - 26.31%.

Business insights
Quarter			Revenue	Revenue 	contribution
Q1 2023			1,247,650.49		24.86%
Q2 2023			1,246,529.71		24.83%
Q3 2023			1,185,251.76		23.61%
Q4 2023			1,320,505.26		26.31%

Three important observations:
1. Q4 was the strongest quarter.
2. Q3 was the weakest quarter.
3. Revenue increased by approximately 11.41% from Q3 to Q4.
This suggests an opportunity to investigate what drove the stronger Q4 performance, such as product mix, regional demand, or promotional activity.)

-- ## 17. Year-over-Year (YoY) Revenue Analysis

WITH monthly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date)
),

yearly_comparison AS (
    SELECT
        Sales_Year,
        Sales_Month,
        Total_Revenue,

        LAG(Total_Revenue, 1) OVER (
            PARTITION BY Sales_Month
            ORDER BY Sales_Year
        ) AS Previous_Year_Revenue

    FROM monthly_sales
)

SELECT
    Sales_Year,
    Sales_Month,
    ROUND(Total_Revenue, 2) AS Current_Revenue,
    ROUND(Previous_Year_Revenue, 2) AS Previous_Year_Revenue,

    ROUND(
        (Total_Revenue - Previous_Year_Revenue)
        * 100.0 / Previous_Year_Revenue,
        2
    ) AS YoY_Growth_Percentage

FROM yearly_comparison
ORDER BY Sales_Year, Sales_Month;

Metric						January 2024
Current revenue	  	 		19,328.01
January 2023 revenue		476,092.36
Revenue difference			−456,764.35
YoY growth					−95.94%

calculation is correct.
NULL?
Because your dataset has no corresponding months from 2022 or later months from 2024. 
January is the only month with a matching previous-year record.

Business caution: January 2024 has only three sales records, 
so the −95.94% growth is not a fair full-month comparison.

## 18. Sales Representative Monthly Performance

WITH monthly_rep_sales AS (
    SELECT
        Sales_Rep,
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Monthly_Revenue,
        SUM(Quantity_Sold) AS Monthly_Quantity
    FROM sales_clean
    GROUP BY
        Sales_Rep,
        YEAR(Sale_Date),
        MONTH(Sale_Date)
)

SELECT
    Sales_Rep,
    Sales_Year,
    Sales_Month,
    ROUND(Monthly_Revenue, 2) AS Monthly_Revenue,
    Monthly_Quantity,

    RANK() OVER (
        PARTITION BY Sales_Year, Sales_Month
        ORDER BY Monthly_Revenue DESC
    ) AS Monthly_Rank

FROM monthly_rep_sales

ORDER BY
    Sales_Year,
    Sales_Month,
    Monthly_Rank;
    
- January 2023: Eve ranked first with revenue of 120,821.53.
- February 2023: David ranked first with revenue of 89,291.70.
- March 2023: Eve ranked first with revenue of 113,311.44.
- October 2023: David ranked first with revenue of 192,511.34.
- December 2023: David ranked first with revenue of 124,671.37.

Who ranked first most often?
Based on your complete 2023 results:
Sales Representative		1st-place finishes
Bob									3
David								3
Eve									3
Charlie								2
Alice								1
There is a three-way tie: Bob, 
David and Eve each ranked first in 3 months.

Alice ranked first in January 2024, but that month is incomplete, 
so we exclude it from the full-year comparison.

## 19. monthly wins

WITH monthly_rep_sales AS (
    SELECT
        Sales_Rep,
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Monthly_Revenue
    FROM sales_clean
    GROUP BY
        Sales_Rep,
        YEAR(Sale_Date),
        MONTH(Sale_Date)
),

monthly_rankings AS (
    SELECT
        Sales_Rep,
        Sales_Year,
        Sales_Month,
        RANK() OVER (
            PARTITION BY Sales_Year, Sales_Month
            ORDER BY Monthly_Revenue DESC
        ) AS Monthly_Rank
    FROM monthly_rep_sales
)

SELECT
    Sales_Rep,
    COUNT(*) AS First_Place_Finishes
FROM monthly_rankings
WHERE Monthly_Rank = 1
  AND Sales_Year = 2023
GROUP BY Sales_Rep
ORDER BY First_Place_Finishes DESC;

January and February 2023 winners
- January: Eve — 120,821.53 revenue.
- February: David — 89,291.70 revenue.

2. Monthly first-place rankings
Sales Rep	Months ranked 1st
Eve					3
David				3
Bob					3
Charlie				2
Alice				1

There is a three-way tie between Eve, David and Bob. Each ranked first in 3 months.

Business insights
- Eve performed strongly in January, March and July.
- David had a particularly strong October, generating 192,511.34.
- Bob led in May, June and August.
- Charlie led in April and September.
- Alice led only in November.
Important: Winning the most months is not the same as generating the highest total annual revenue. 
David still leads overall in total revenue.


## 20. Sales Rep Performance — Revenue vs Quantity

SELECT
    Sales_Rep,

    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,

    SUM(Quantity_Sold) AS Total_Quantity,

    ROUND(
        SUM(Sales_Amount) / SUM(Quantity_Sold), 2
    ) AS Revenue_Per_Unit,

    RANK() OVER (
        ORDER BY SUM(Sales_Amount) DESC
    ) AS Revenue_Rank,

    RANK() OVER (
        ORDER BY SUM(Quantity_Sold) DESC
    ) AS Quantity_Rank

FROM sales_clean

GROUP BY Sales_Rep

ORDER BY Total_Revenue DESC;


Highest total revenue	- David
Highest total quantity	- David
Same representative leads both? - 	Yes
Highest revenue per unit - Bob

Business insights

David — Overall leader
- Highest revenue: 1,141,737.36
- Highest quantity: 6,042
- Ranks first in both metrics.

Bob — Highest revenue per unit
- Revenue per unit: 217.20
- Despite ranking third in quantity, Bob ranks second in revenue.
- This could indicate a higher-value product mix.

Eve — Strong quantity performance
- Sells 5,287 units, ranking second.
- However, revenue per unit is 183.50, 
the lowest among the five representatives.

Charlie — Opportunity for improvement
- Lowest revenue and quantity.
- Worth investigating product mix, 
sales opportunities and territory performance before concluding why.


## 21. Regional Sales Performance by Sales Representative

SELECT
    Region,
    Sales_Rep,

    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,

    SUM(Quantity_Sold) AS Total_Quantity,

    RANK() OVER (
        PARTITION BY Region
        ORDER BY SUM(Sales_Amount) DESC
    ) AS Regional_Rank

FROM sales_clean

GROUP BY
    Region,
    Sales_Rep

ORDER BY
    Region,
    Regional_Rank;
    
Key business insights
Bob — Strong in multiple regions
- Ranked first in East and West.
- Ranked second in South.
- Ranked fifth in North.
- His performance varies considerably by region.

David — Strong regional performer
- Ranked first in South.
- Ranked second in East and West.
- Ranked third in North.
- Demonstrates relatively consistent performance.

Eve — North specialist
- Ranked first in North.
- Ranked fourth in East and West, and fourth in South.

Charlie — Needs further investigation
- Ranked fifth in East and South.
- Ranked second in North.
- Ranked third in West.

1. North: Eve.
2. South: David.
3. East: Bob; West: Bob.
4. David is the most consistent across regions, 
ranking in the top three in all four regions.

## 22. Customer Type Performance by Region

SELECT
    Region,
    Customer_Type,

    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,

    SUM(Quantity_Sold) AS Total_Quantity,

    COUNT(*) AS Sales_Records,

    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record,

    ROUND(
        SUM(Sales_Amount) * 100 /
        SUM(SUM(Sales_Amount)) OVER (PARTITION BY Region),
        2
    ) AS Regional_Revenue_Percentage

FROM sales_clean

GROUP BY
    Region,
    Customer_Type

ORDER BY
    Region,
    Total_Revenue DESC;
    
- Highest Returning customer revenue: West — 689,324.17
- Highest New customer revenue: North — 762,511.35
- Highest New customer revenue contribution: North — 55.67%

Business insights

East and North
- New customers contribute more than 50% of regional revenue.
- There may be an opportunity to convert more of these customers into returning customers.

South and West
- Returning customers contribute more than 55% of revenue.
- These regions may benefit from customer loyalty and repeat-purchase initiatives.)

West
- Returning customers generate the highest average revenue per record: 5,427.75.
- This is worth investigating further to understand their purchasing behaviour.



## 23. Payment Method Analysis

SELECT
    Payment_Method,

    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,

    COUNT(*) AS Sales_Records,

    SUM(Quantity_Sold) AS Total_Quantity,

    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record,

    ROUND(
        SUM(Sales_Amount) * 100 /
        SUM(SUM(Sales_Amount)) OVER (),
        2
    ) AS Revenue_Contribution_Percentage

FROM sales_clean

GROUP BY Payment_Method

ORDER BY Total_Revenue DESC;

-- Highest revenue: Credit Card
-- Highest average revenue per record: Credit Card — 5,094.39
-- Least preferred by record count: Cash — 313 records

-- Business insights
- Credit Card leads with 35.02% of total revenue.
- Bank Transfer is very close, contributing 34.22%.
- Cash contributes 30.77%, making it the lowest of the three.
- Payment preferences are relatively balanced.
One interesting observation: Bank Transfer has the highest quantity sold (8,696), 
but Credit Card generates the highest revenue. This suggests differences in average revenue per unit.

## 24. Payment Method Performance by Region

WITH payment_region AS (
    SELECT
        Region,
        Payment_Method,
        SUM(Sales_Amount) AS Total_Revenue,
        COUNT(*) AS Sales_Records,
        SUM(Quantity_Sold) AS Total_Quantity
    FROM sales_clean
    GROUP BY
        Region,
        Payment_Method
)

SELECT
    Region,
    Payment_Method,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Sales_Records,
    Total_Quantity,

    RANK() OVER (
        PARTITION BY Region
        ORDER BY Total_Revenue DESC
    ) AS Regional_Rank

FROM payment_region

ORDER BY
    Region,
    Regional_Rank;
    
East: Credit Card.
2. North: Credit Card.
3. South: Bank Transfer.
4. West: Bank Transfer.

No, Credit Card is not the leader across all regions. It leads in East and North, while Bank Transfer leads in South and West.)
3. Business insights
- East and North: Credit Card is the strongest revenue-generating payment method.
- South and West: Bank Transfer generates the highest revenue.
- North: Credit Card generates the highest regional payment-method revenue at 518,727.68.
- West: Bank Transfer leads Credit Card by 27,808.47.
A possible business recommendation is to maintain convenient payment options across all regions rather than promoting only one payment method.



## 25. Product Category vs Sales Channel Analysis

WITH category_channel AS (
    SELECT
        Product_Category,
        Sales_Channel,
        SUM(Sales_Amount) AS Total_Revenue,
        SUM(Quantity_Sold) AS Total_Quantity,
        COUNT(*) AS Sales_Records
    FROM sales_clean
    GROUP BY
        Product_Category,
        Sales_Channel
)

SELECT
    Product_Category,
    Sales_Channel,

    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Total_Quantity,
    Sales_Records,

    ROUND(
        Total_Revenue * 100 /
        SUM(Total_Revenue) OVER (
            PARTITION BY Product_Category
        ),
        2
    ) AS Category_Revenue_Percentage,

    RANK() OVER (
        PARTITION BY Product_Category
        ORDER BY Total_Revenue DESC
    ) AS Channel_Rank

FROM category_channel

ORDER BY
    Product_Category,
    Channel_Rank;
    
    Food has the highest Retail contribution (55.15%), while Electronics has the highest Online contribution (53.46%).)
    
--Business insights
- Clothing: Retail performs better. Customers may prefer seeing or trying products before purchasing.
- Electronics: Online generates more revenue. Online promotions and product discovery may be worth exploring.
- Food: Retail has a strong advantage.
- Furniture: Online performs slightly better, but the channel split is relatively balanced.
These are possible explanations to investigate, not proven customer motivations.

-Business recommendations
1. Focus on improving retail promotions for Clothing and Food.
2. Test online campaigns for Electronics.
3. Maintain both channels for Furniture and compare their operating costs before reallocating resources.
4. Monitor channel revenue contribution over time.



## 25. Monthly Sales Trend by Customer Type

WITH monthly_customer_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        Customer_Type,
        SUM(Sales_Amount) AS Total_Revenue,
        COUNT(*) AS Sales_Records,
        SUM(Quantity_Sold) AS Total_Quantity
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date),
        Customer_Type
)

SELECT
    Sales_Year,
    Sales_Month,
    Customer_Type,

    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Sales_Records,
    Total_Quantity,

    ROUND(
        Total_Revenue * 100 /
        SUM(Total_Revenue) OVER (
            PARTITION BY Sales_Year, Sales_Month
        ),
        2
    ) AS Monthly_Revenue_Percentage

FROM monthly_customer_sales

ORDER BY
    Sales_Year,
    Sales_Month,
    Customer_Type;
    
Important business insights
- New customers performed particularly well in February and July.
- Returning customers performed particularly well in April, August and October.
- November was almost evenly split between the two segments.
- Overall revenue from both segments is remarkably balanced.
Business recommendation: Investigate what drove Returning customer revenue in April, 
August and October. Consider testing similar campaigns or offers in other months.

Remember, without Customer_ID, we cannot independently verify customer retention or repeat purchases.)

## 26. Discount Impact on Sales Revenue

SELECT
    CASE
        WHEN Discount <= 10 THEN '0%-10%'
        WHEN Discount <= 20 THEN '>10%-20%'
        ELSE '>20%-30%'
    END AS Discount_Band,

    COUNT(*) AS Sales_Records,

    ROUND(AVG(Discount), 2) AS Average_Discount,

    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,

    SUM(Quantity_Sold) AS Total_Quantity,

    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record

FROM sales_clean

GROUP BY Discount_Band

ORDER BY Average_Discount;

Key observations
- The 0%–10% band has the most sales records (350) and the highest quantity (9,125).
- The 20%–30% band generates the highest revenue (1,752,450.74).
- The 20%–30% band also has the highest average revenue per record (5,139.15).
- The 10%–20% band has the lowest total revenue.

Business interpretation
Higher discounts are associated with higher average revenue per record in this dataset, but that doesn't prove discounts caused higher revenue.

Other factors could influence this:
- Product category
- Product prices
- Quantity purchased
- Customer purchasing behaviour*/)



-- ## 26. Discount Impact by Product Category

SELECT
    Product_Category,

    CASE
        WHEN Discount <= 10 THEN '0%-10%'
        WHEN Discount <= 20 THEN '>10%-20%'
        ELSE '>20%-30%'
    END AS Discount_Band,

    COUNT(*) AS Sales_Records,

    ROUND(AVG(Discount), 2) AS Average_Discount,

    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,

    SUM(Quantity_Sold) AS Total_Quantity,

    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Record

FROM sales_clean

GROUP BY
    Product_Category,
    Discount_Band

ORDER BY
    Product_Category,
    Average_Discount;
    
    Highest average discount :

Clothing — approximately 16.02% overall.

Which discount band generates the highest revenue?
Category	Highest revenue discount band	Revenue
Clothing	20%–30%	507,393.76
Electronics	0%–10%	530,842.94
Food	20%–30%	479,906.05
Furniture	20%–30%	477,152.88

 Does the highest discount band always generate the highest revenue?
No. Electronics is the exception.
- Clothing: highest revenue comes from the 20%–30% band.
- Electronics: highest revenue comes from the 0%–10% band.
- Food: highest revenue comes from the 20%–30% band.
- Furniture: highest revenue comes from the 20%–30% band.

3. Business insights
Clothing
- Higher discounts are associated with higher revenue.
- The 20%–30% band also has the highest average revenue per record.

Electronics
- Lower discounts generate the highest revenue.
- Revenue declines as the discount band increases.
- This category deserves attention before offering aggressive discounts.

Food

- The 20%–30% band generates the highest revenue and average revenue per record.

Furniture

- The 20%–30% band generates the highest revenue and quantity.

These are associations, not proof of discount effectiveness.
 We should consider product prices,
 margins and sales mix before recommending discount changes.
 
 
 ## 27. Sales Performance by Year and Quarter
 
 WITH quarterly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,

        QUARTER(Sale_Date) AS Sales_Quarter,

        SUM(Sales_Amount) AS Total_Revenue,

        SUM(Quantity_Sold) AS Total_Quantity,

        COUNT(*) AS Sales_Records

    FROM sales_clean

    GROUP BY
        YEAR(Sale_Date),
        QUARTER(Sale_Date)
),

quarterly_comparison AS (
    SELECT
        *,

        LAG(Total_Revenue) OVER (
            ORDER BY Sales_Year, Sales_Quarter
        ) AS Previous_Quarter_Revenue

    FROM quarterly_sales
)

SELECT
    Sales_Year,
    Sales_Quarter,

    ROUND(Total_Revenue, 2) AS Total_Revenue,

    Total_Quantity,
    Sales_Records,

    ROUND(Previous_Quarter_Revenue, 2) AS Previous_Quarter_Revenue,

    ROUND(
        (Total_Revenue - Previous_Quarter_Revenue)
        * 100 / NULLIF(Previous_Quarter_Revenue, 0),
        2
    ) AS QoQ_Growth_Percentage

FROM quarterly_comparison

ORDER BY Sales_Year, Sales_Quarter;

Highest revenue quarter in 2023 - Q4 2023 — 1,320,505.26.
Highest positive QoQ growth  - Q4 2023 — +11.41%.
Largest decline  -  Q3 2023 — -4.92%.

Business insights
- Q4 was the strongest quarter of 2023.
- Q3 experienced a revenue decline of 4.92%.
- Q4 recovered strongly, growing by 11.41%.
- Q4 also had the highest sales quantity and number of records.
Business recommendation: Investigate what contributed to Q4's strong performance and whether similar seasonal campaigns or sales activities could be repeated.



## 28. Top 3 Sales Representatives in Each Region

WITH regional_rep_sales AS (
    SELECT
        Region,
        Sales_Rep,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY
        Region,
        Sales_Rep
),

ranked_reps AS (
    SELECT
        Region,
        Sales_Rep,
        Total_Revenue,

        DENSE_RANK() OVER (
            PARTITION BY Region
            ORDER BY Total_Revenue DESC
        ) AS Revenue_Rank

    FROM regional_rep_sales
)

SELECT
    Region,
    Sales_Rep,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Revenue_Rank

FROM ranked_reps

WHERE Revenue_Rank <= 3

ORDER BY
    Region,
    Revenue_Rank;
    
    
- North: Eve leads, followed by Charlie and David.
- East: Bob is the top performer.
- David appears in the top three in all four regions.
- Bob leads in two regions: East and West.
2. Business insight
--David's consistent top-three performance across all regions suggests strong geographical consistency.
 Bob performs particularly well in the East and West, while Eve leads in the North.
 
 
 
 ## 29. Sales Representative Contribution to Regional Revenue
 
WITH regional_rep_sales AS (
    SELECT
        Region,
        Sales_Rep,
        SUM(Sales_Amount) AS Rep_Revenue
    FROM sales_clean
    GROUP BY Region, Sales_Rep
)

SELECT
    Region,
    Sales_Rep,
    ROUND(Rep_Revenue, 2) AS Rep_Revenue,

    ROUND(
        SUM(Rep_Revenue) OVER (
            PARTITION BY Region
        ), 2
    ) AS Regional_Revenue,

    ROUND(
        Rep_Revenue * 100.0 /
        SUM(Rep_Revenue) OVER (
            PARTITION BY Region
        ), 2
    ) AS Revenue_Contribution_Percentage

FROM regional_rep_sales
ORDER BY Region, Revenue_Contribution_Percentage DESC;

1. North's top 3: Eve, Charlie, David.
2. East's leader: Bob, with revenue of 309,876.11.
3. Representative in the top 3 across all four regions: David.

Some interesting findings:
- East: Bob contributes 24.60% of regional revenue.
- North: Eve contributes 22.21%.
- South: David contributes 26.98%, the highest individual contribution across all four regions.
- West: Bob contributes 23.18%.
The percentages add up to approximately 100% within each region. Small rounding differences are normal.

3. Business insights
- David consistently performs strongly across regions, appearing in the top three everywhere.
- Bob leads in both East and West.
- Eve leads in North.
- David leads in South and contributes more than one-quarter of its revenue.
- Charlie ranks third in West and North but is not in the top three in East or South.
These findings can help management identify strong performers and investigate whether successful sales strategies can be shared across regions.



## 30. Regional Revenue Concentration Analysis

USE sales_analysis;
WITH rep_revenue AS (
    SELECT
        Region,
        Sales_Rep,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Region, Sales_Rep
),
ranked_reps AS (
    SELECT
        Region,
        Sales_Rep,
        Total_Revenue,
        DENSE_RANK() OVER (
            PARTITION BY Region
            ORDER BY Total_Revenue DESC
        ) AS Revenue_Rank,
        SUM(Total_Revenue) OVER (
            PARTITION BY Region
        ) AS Regional_Revenue
    FROM rep_revenue
)
SELECT
    Region,
    Sales_Rep,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Revenue_Rank,
    ROUND(
        Total_Revenue / Regional_Revenue * 100, 2
    ) AS Contribution_Percentage
FROM ranked_reps
WHERE Revenue_Rank <= 2
ORDER BY Region, Revenue_Rank;

Business insights
South — highest concentration
- David and Bob generate 48.74% of South's revenue.
- Almost half of the region's revenue comes from just two representatives.
- Management should understand what makes their performance strong and develop the rest of the team.
North — lowest concentration
- Eve and Charlie contribute 44.10%.
- Revenue is comparatively more distributed among the five representatives.
East and West

- Both regions show similar concentration, with their top two representatives contributing around 45–47%.

Remember: concentration alone doesn't prove a problem. It is a signal worth monitoring, especially if a top performer leaves or their performance declines.


## 30. Top and Bottom Performing Products

SELECT
    COUNT(DISTINCT Product_ID) AS Unique_Products
FROM sales_clean;


Top 5 and Bottom 5 products by revenue.
SELECT
    Product_ID,
    ROUND(SUM(Sales_Amount) ,2) AS Total_Revenue,
    SUM(Quantity_Sold) AS Total_Quantity,
    COUNT(*) AS Total_Sales,
    ROUND(AVG(Sales_Amount), 2) AS Avg_Revenue_Per_Sale
FROM sales_clean
GROUP BY Product_ID
ORDER BY Total_Revenue DESC;

Top performer
 Product 1099 generates the highest revenue: 101,773.87.

An interesting observation: Product 1090 sells the highest quantity among these five (590 units), 
but Product 1099 generates more revenue. 
This shows why we should analyse both revenue and quantity.

Lowest :
Product 1083 is the lowest revenue-generating product.

Top 5 Products by Quantity Sold :
SELECT
    Product_ID,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    SUM(Quantity_Sold) AS Total_Quantity,
    COUNT(*) AS Total_Sales
FROM sales_clean
GROUP BY Product_ID
ORDER BY Total_Quantity DESC
LIMIT 5;

revenue vs quantity rankings

Notice these interesting differences:
- Product 1099: Ranks 1st in revenue but 4th in quantity.
- Product 1090: Ranks 1st in quantity but 4th in revenue.
- Product 1062: Ranks 3rd in quantity but doesn't appear in the top 5 by revenue.
- Product 1092: Performs strongly in both rankings.
Key insight
Product 1099 generates approximately 101,774 revenue from 502 units, 
while Product 1090 generates approximately 88,043 from 590 units.
This suggests Product 1099 generates more revenue per unit sold, 
although we should examine actual pricing and discounts before drawing conclusions.

## 31. Revenue per unit by product

SELECT
    Product_ID,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    SUM(Quantity_Sold) AS Total_Quantity,
    ROUND(
        SUM(Sales_Amount) / SUM(Quantity_Sold), 2
    ) AS Revenue_Per_Unit
FROM sales_clean
GROUP BY Product_ID
ORDER BY Revenue_Per_Unit DESC
LIMIT 10;

Business insights

Product 1065 is the standout performer.
- Revenue: 50,350.08
- Quantity sold: 105
- Revenue per unit: 479.52

Comparing it with Product 1099:
Metric					Product 1065				Product 1099
Revenue					50,350.08						101,773.87
Quantity				105								502
Revenue/unit			479.52							202.74

Product 1099 generates more total revenue, but Product 1065 generates considerably more revenue per unit.



## 32. Product Performance by Category

SELECT
    Product_Category,
    COUNT(DISTINCT Product_ID) AS Unique_Products,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    SUM(Quantity_Sold) AS Total_Quantity,
    ROUND(
        SUM(Sales_Amount) / SUM(Quantity_Sold), 2
    ) AS Revenue_Per_Unit
FROM sales_clean
GROUP BY Product_Category
ORDER BY Total_Revenue DESC;

-- Highest revenue: Clothing — 1,313,474.36.
-- Highest quantity sold: Clothing — 6,922 units.
-- Highest revenue per unit: Food — 214.30.
-- highest revenue and quantity aligned -  Yes. Clothing leads both metrics.

3. Business insights
- Clothing: Strongest overall category by revenue and volume. It may be worth investigating what drives its performance.
- Food: Lowest total revenue and quantity, but highest revenue per unit.
- Electronics: Generates more revenue per unit than Clothing and Furniture despite selling fewer units.
- Furniture: Has the lowest revenue per unit (187.33).

One interesting observation: Food generates approximately 13% more revenue per unit than Furniture, despite having lower overall revenue.


## 33. Product Category Ranking Using DENSE_RANK()

WITH category_revenue AS (
    SELECT
        Product_Category,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Product_Category
),
category_ranking AS (
    SELECT
        Product_Category,
        Total_Revenue,
        DENSE_RANK() OVER (
            ORDER BY Total_Revenue DESC
        ) AS Revenue_Rank
    FROM category_revenue
)
SELECT
    Product_Category,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Revenue_Rank
FROM category_ranking
ORDER BY Revenue_Rank;

Findings : 

1. First: Clothing.
2. Fourth: Food.

## 34. Product Performance Across Regions

WITH regional_category_sales AS (
    SELECT
        Region,
        Product_Category,
        SUM(Sales_Amount) AS Total_Revenue,
        SUM(Quantity_Sold) AS Total_Quantity
    FROM sales_clean
    GROUP BY Region, Product_Category
),
category_ranking AS (
    SELECT
        Region,
        Product_Category,
        Total_Revenue,
        Total_Quantity,
        DENSE_RANK() OVER (
            PARTITION BY Region
            ORDER BY Total_Revenue DESC
        ) AS Revenue_Rank
    FROM regional_category_sales
)
SELECT
    Region,
    Product_Category,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Total_Quantity,
    Revenue_Rank
FROM category_ranking
ORDER BY Region, Revenue_Rank;

Business insights
East – Clothing dominates
- Clothing generates the highest revenue (356,670.40).
- It also sells 1,797 units.
North – Furniture dominates
- Furniture generates 394,983.35, the highest category revenue among all four regions.
- Clothing sells slightly more units (1,939 vs. 1,927), but Furniture generates more revenue.
South – Food dominates
- Food generates 301,187.51.
- Electronics is second with 293,663.96.
West – Food leads narrowly
- Food generates 315,735.51.
- Clothing follows very closely at 314,309.

Product preferences and revenue performance vary by region. 
A company could consider region-specific marketing and inventory strategies rather than applying the same product strategy everywhere.



## 35. Product Category Revenue Contribution by Region

SELECT
    Region,
    Product_Category,
    ROUND(SUM(Sales_Amount), 2) AS Category_Revenue,

    ROUND(
        SUM(Sales_Amount) /
        SUM(SUM(Sales_Amount)) OVER (
            PARTITION BY Region
        ) * 100, 2
    ) AS Revenue_Contribution_Percentage

FROM sales_clean
GROUP BY
    Region,
    Product_Category
ORDER BY
    Region,
    Revenue_Contribution_Percentage DESC;
    
    
    Highest contribution in East: Clothing — 28.31%.

2. Highest contribution in North: Furniture — 28.84%.

3. Lowest contribution in each region:
Region	Lowest category			Contribution
East	Furniture				  21.76%
North	Food						18.91%
South	Clothing					23.35%
West	Furniture					24.40%

 percentages add up to 100% - Yes, approximately. Small differences can occur due to rounding.

 Business insights :
- East: Clothing is particularly important, contributing over 28% of regional revenue.
- North: Furniture leads, while Food contributes less than 19%. This may be worth investigating.
- South: Revenue is relatively balanced across all four categories.
- West: All four categories contribute between 24.40% and 25.55%, 
making it the most evenly distributed region.
One important takeaway: West has the most balanced category revenue distribution, 
whereas North has a more noticeable difference between its strongest and weakest categories.


## 36. Identify the Best Product in Each Region

WITH product_region_sales AS (
    SELECT
        Region,
        Product_ID,
        SUM(Sales_Amount) AS Total_Revenue,
        SUM(Quantity_Sold) AS Total_Quantity
    FROM sales_clean
    GROUP BY Region, Product_ID
),
ranked_products AS (
    SELECT
        Region,
        Product_ID,
        Total_Revenue,
        Total_Quantity,
        DENSE_RANK() OVER (
            PARTITION BY Region
            ORDER BY Total_Revenue DESC
        ) AS Product_Rank
    FROM product_region_sales
)
SELECT
    Region,
    Product_ID,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Total_Quantity,
    Product_Rank
FROM ranked_products
WHERE Product_Rank <= 3
ORDER BY Region, Product_Rank;

-- East: Product 1033.
-- North: Product 1089.
-- South: Product 1096.
-- West: Product 1001.

Product 1092 appears in the top three in both East and South.

Business insights:

- Product 1033 is the strongest product in East, generating 51,944.37.
- Product 1089 leads North, with 40,406.71.
- Product 1096 leads South, with 40,642.45.
- Product 1001 leads West, with 43,103.64.
- Product 1092 performs consistently well in East and South.
An interesting observation: Product 1092 sells 318 units in East but only 106 in South.
Its regional performance varies significantly.



## 37. Product Revenue Contribution Within Each Region 

WITH product_region_sales AS (
    SELECT
        Region,
        Product_ID,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Region, Product_ID
),
product_contribution AS (
    SELECT
        Region,
        Product_ID,
        Total_Revenue,
        SUM(Total_Revenue) OVER (
            PARTITION BY Region
        ) AS Regional_Revenue
    FROM product_region_sales
)
SELECT
    Region,
    Product_ID,
    ROUND(Total_Revenue, 2) AS Product_Revenue,
    ROUND(Regional_Revenue, 2) AS Regional_Revenue,
    ROUND(
        Total_Revenue / Regional_Revenue * 100, 2
    ) AS Contribution_Percentage
FROM product_contribution
ORDER BY Region, Contribution_Percentage DESC;

Business insights
East — highest product concentration
- Its top three products contribute 11.06% of regional revenue.
- Product 1033 alone contributes 4.12%.
North — lowest product concentration
- Its top three products contribute just 7.92%.
- Revenue is more distributed across its products.
South and West
- South's top three products contribute 9.25%.
- West's top three contribute 8.47%.
Important conclusion: East is the most dependent on its top three products, 
while North has the most distributed product revenue.

However, even in East, the top three products generate only around 11% of revenue. 
This suggests that revenue is not heavily concentrated in just three products.



## 38. Products with No Sales in Certain Regions

SELECT
    Product_ID,
    COUNT(DISTINCT Region) AS Regions_Sold,
    GROUP_CONCAT(
        DISTINCT Region
        ORDER BY Region
    ) AS Regions
FROM sales_clean
GROUP BY Product_ID
HAVING COUNT(DISTINCT Region) < 4
ORDER BY Regions_Sold, Product_ID;

Business insights
- Products 1041 and 1083 have the narrowest regional distribution.
- 25 other products are missing from exactly one region.
- 73 products have recorded sales in all four regions.
This gives management an opportunity to investigate regional distribution gaps.

However, absence of recorded sales doesn't automatically mean a product is unavailable. 
It could reflect demand, stock availability, or simply the limited period covered by the dataset.



## 39. Identify the Missing Region for Each Product

WITH all_regions AS (
    SELECT DISTINCT Region
    FROM sales_clean
),
all_products AS (
    SELECT DISTINCT Product_ID
    FROM sales_clean
),
product_region_matrix AS (
    SELECT
        p.Product_ID,
        r.Region
    FROM all_products p
    CROSS JOIN all_regions r
)
SELECT
    prm.Product_ID,
    prm.Region AS Missing_Region
FROM product_region_matrix prm
LEFT JOIN sales_clean s
    ON prm.Product_ID = s.Product_ID
    AND prm.Region = s.Region
WHERE s.Product_ID IS NULL
ORDER BY prm.Product_ID, prm.Region;

Business interpretation
- 73 products are sold across all four regions.
- 25 products are sold in exactly three regions.
- 2 products (1041 and 1083) are sold in only two regions.
- No product is limited to just one region.
Business recommendation: Investigate why products 1041 and 1083 have the narrowest regional distribution. 
Their availability, demand, and sales potential in the missing regions could be worth exploring.



## 40. Product Regional Coverage Percentage


SELECT
    Product_ID,
    COUNT(DISTINCT Region) AS Regions_Sold,
    ROUND(
        COUNT(DISTINCT Region) * 100.0 /
        (SELECT COUNT(DISTINCT Region) FROM sales_clean),
        2
    ) AS Regional_Coverage_Percentage
FROM sales_clean
GROUP BY Product_ID
ORDER BY Regional_Coverage_Percentage ASC, Product_ID;

Business insights
1. 73% of the products have complete geographical coverage.
2. 25% are missing from one region.
3. Only 2% have limited coverage across just two regions.
Recommendation: Investigate the two products with 50% coverage first. 
Their expansion opportunities may be worth evaluating using regional demand and revenue data.



## 41. Regional Product Revenue Contribution


WITH product_revenue AS (
    SELECT
        Region,
        Product_ID,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Region, Product_ID
),
regional_revenue AS (
    SELECT
        Region,
        SUM(Total_Revenue) AS Region_Total_Revenue
    FROM product_revenue
    GROUP BY Region
)
SELECT
    p.Region,
    p.Product_ID,
    ROUND(p.Total_Revenue, 2) AS Product_Revenue,
    ROUND(
        p.Total_Revenue * 100.0 /
        r.Region_Total_Revenue, 2
    ) AS Revenue_Contribution_Percentage
FROM product_revenue p
JOIN regional_revenue r
    ON p.Region = r.Region
ORDER BY
    p.Region,
    Revenue_Contribution_Percentage DESC;

Business insights
- East: Product 1033 is the strongest product, contributing 4.12% of regional revenue.
- North: Product 1089 leads with 2.95%.
- South: Product 1096 leads with 3.52%.
- West: Product 1001 leads with 3.49%.
One interesting observation: East's top three products contribute 11.06% of regional revenue, 
compared with North's 7.92%. East has the highest top-three product concentration.

This suggests East's revenue is somewhat more concentrated in its leading products, 
while North's revenue is more distributed.



## 42. Product Performance Classification (High, Medium, Low)


WITH product_performance AS (
    SELECT
        Product_ID,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Product_ID
)
SELECT
    Product_ID,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    CASE
        WHEN Total_Revenue > 60000 THEN 'High'
        WHEN Total_Revenue >= 30000 THEN 'Medium'
        ELSE 'Low'
    END AS Performance_Category
FROM product_performance
ORDER BY Total_Revenue DESC;

Business insights
1. 31% High performers: These products generate more than 60,000 in revenue each.
2. 48% Medium performers: This is the largest group and may contain products with potential to move into the High category.
3. 21% Low performers: These products deserve further investigation.
Product 1099 is the highest revenue-generating product, with 101,773.87. Product 1083 is the lowest, with 8,059.05.

Remember: low revenue doesn't automatically mean low profitability. 
We would need cost and margin information to establish that



## 43. Count Products in Each Performance Category


WITH product_performance AS (
    SELECT
        Product_ID,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Product_ID
),
classified_products AS (
    SELECT
        Product_ID,
        CASE
            WHEN Total_Revenue > 60000 THEN 'High'
            WHEN Total_Revenue >= 30000 THEN 'Medium'
            ELSE 'Low'
        END AS Performance_Category
    FROM product_performance
)
SELECT
    Performance_Category,
    COUNT(*) AS Total_Products,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS Product_Percentage
FROM classified_products
GROUP BY Performance_Category
ORDER BY
    CASE Performance_Category
        WHEN 'High' THEN 1
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 3
    END;

Business insight: More than half of the products fall into the Medium category. 
These products could be investigated to identify opportunities to increase revenue.



## 44. Product Quantity vs Revenue Analysis


WITH product_metrics AS (
    SELECT
        Product_ID,
        SUM(Quantity_Sold) AS Total_Quantity,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Product_ID
),
overall_average AS (
    SELECT
        AVG(Total_Quantity) AS Avg_Quantity,
        AVG(Total_Revenue) AS Avg_Revenue
    FROM product_metrics
)
SELECT
    p.Product_ID,
    p.Total_Quantity,
    ROUND(p.Total_Revenue, 2) AS Total_Revenue,
    CASE
        WHEN p.Total_Quantity >= a.Avg_Quantity
             AND p.Total_Revenue >= a.Avg_Revenue
            THEN 'High Quantity - High Revenue'
        WHEN p.Total_Quantity >= a.Avg_Quantity
             AND p.Total_Revenue < a.Avg_Revenue
            THEN 'High Quantity - Low Revenue'
        WHEN p.Total_Quantity < a.Avg_Quantity
             AND p.Total_Revenue >= a.Avg_Revenue
            THEN 'Low Quantity - High Revenue'
        ELSE 'Low Quantity - Low Revenue'
    END AS Product_Segment
FROM product_metrics p
CROSS JOIN overall_average a
ORDER BY p.Total_Revenue DESC;

Interesting findings
- High Quantity – High Revenue: Products such as 1090, 1092 and 1099 perform strongly on both measures.
- High Quantity – Low Revenue: Products such as 1030 and 1067 sell relatively high quantities but generate below-average revenue.
- Low Quantity – High Revenue: Product 1065 is particularly interesting: only 105 units sold, but revenue is 50,350.08.
- Low Quantity – Low Revenue: Products such as 1041, 1031 and 1083 are below average on both measures.



## 45. Summarize the Four Product Segments


WITH product_metrics AS (
    SELECT
        Product_ID,
        SUM(Quantity_Sold) AS Total_Quantity,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Product_ID
),
overall_average AS (
    SELECT
        AVG(Total_Quantity) AS Avg_Quantity,
        AVG(Total_Revenue) AS Avg_Revenue
    FROM product_metrics
),
product_segments AS (
    SELECT
        p.Product_ID,
        p.Total_Quantity,
        p.Total_Revenue,
        CASE
            WHEN p.Total_Quantity >= a.Avg_Quantity
                 AND p.Total_Revenue >= a.Avg_Revenue
                THEN 'High Quantity - High Revenue'
            WHEN p.Total_Quantity >= a.Avg_Quantity
                 AND p.Total_Revenue < a.Avg_Revenue
                THEN 'High Quantity - Low Revenue'
            WHEN p.Total_Quantity < a.Avg_Quantity
                 AND p.Total_Revenue >= a.Avg_Revenue
                THEN 'Low Quantity - High Revenue'
            ELSE 'Low Quantity - Low Revenue'
        END AS Product_Segment
    FROM product_metrics p
    CROSS JOIN overall_average a
)
SELECT
    Product_Segment,
    COUNT(*) AS Total_Products,
    ROUND(SUM(Total_Quantity), 2) AS Total_Quantity,
    ROUND(SUM(Total_Revenue), 2) AS Total_Revenue,
    ROUND(
        SUM(Total_Revenue) * 100.0 /
        (SELECT SUM(Total_Revenue) FROM product_metrics),
        2
    ) AS Revenue_Contribution_Percentage
FROM product_segments
GROUP BY Product_Segment
ORDER BY Total_Revenue DESC;

Insights:
1. Strong performers: 34 products generate 47.30% of total revenue. These products deserve attention for inventory availability and continued promotion.
2. Low performers: 47 products generate 32.76% of revenue. Investigate their demand, pricing and regional distribution before deciding whether to improve or discontinue them.
3. High-value products: 12 products generate 14.07% of revenue despite selling below-average quantities. Their pricing and positioning deserve further investigation.
4. Volume without equivalent revenue: 7 products sell relatively high quantities but generate only 5.86% of revenue. Investigate their pricing and product mix.
Note: The displayed percentages total 99.99% because of rounding.



## 46. Identify Each Product's Best-Performing Region


WITH regional_product_revenue AS (
    SELECT
        Product_ID,
        Region,
        SUM(Sales_Amount) AS Regional_Revenue
    FROM sales_clean
    GROUP BY Product_ID, Region
),
ranked_products AS (
    SELECT
        Product_ID,
        Region,
        Regional_Revenue,
        ROW_NUMBER() OVER (
            PARTITION BY Product_ID
            ORDER BY Regional_Revenue DESC
        ) AS Region_Rank
    FROM regional_product_revenue
)
SELECT
    Product_ID,
    Region AS Best_Region,
    ROUND(Regional_Revenue, 2) AS Highest_Revenue
FROM ranked_products
WHERE Region_Rank = 1
ORDER BY Product_ID;

Business insights
Looking at your results:
- East: Strongest market for products 1033, 1092 and 1099.
- North: Strongest market for products 1089, 1050 and 1069.
- South: Strongest market for products 1096 and 1061.
- West: Strongest market for products 1001, 1044 and 1058.
One important distinction: a product's best region is not necessarily its most profitable region. We are comparing revenue only.



## 47. Identify Seasonal Sales Patterns


WITH monthly_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        SUM(Sales_Amount) AS Monthly_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date)
),
seasonal_analysis AS (
    SELECT
        Sales_Month,
        COUNT(*) AS Years_Recorded,
        AVG(Monthly_Revenue) AS Average_Monthly_Revenue,
        MAX(Monthly_Revenue) AS Highest_Revenue,
        MIN(Monthly_Revenue) AS Lowest_Revenue
    FROM monthly_sales
    WHERE Sales_Year = 2023
    GROUP BY Sales_Month
)
SELECT
    Sales_Month,
    Years_Recorded,
    ROUND(Average_Monthly_Revenue, 2) AS Average_Revenue,
    ROUND(Highest_Revenue, 2) AS Highest_Revenue,
    ROUND(Lowest_Revenue, 2) AS Lowest_Revenue
FROM seasonal_analysis
ORDER BY Average_Monthly_Revenue DESC;

- Highest revenue: January — 476,092.36
- Second highest: November — 467,482.90
- Third highest: October — 460,378.78
- Lowest revenue: September — 367,837.60


## 48. Sales Rep Contribution to Monthly Revenue


WITH monthly_rep_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        Sales_Rep,
        SUM(Sales_Amount) AS Rep_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date),
        Sales_Rep
),
monthly_totals AS (
    SELECT
        Sales_Year,
        Sales_Month,
        SUM(Rep_Revenue) AS Monthly_Revenue
    FROM monthly_rep_sales
    GROUP BY Sales_Year, Sales_Month
)
SELECT
    m.Sales_Year,
    m.Sales_Month,
    m.Sales_Rep,
    ROUND(m.Rep_Revenue, 2) AS Rep_Revenue,
    ROUND(t.Monthly_Revenue, 2) AS Monthly_Revenue,
    ROUND(
        m.Rep_Revenue * 100.0 / t.Monthly_Revenue,
        2
    ) AS Revenue_Contribution_Percentage
FROM monthly_rep_sales m
JOIN monthly_totals t
    ON m.Sales_Year = t.Sales_Year
    AND m.Sales_Month = t.Sales_Month
ORDER BY
    m.Sales_Year,
    m.Sales_Month,
    Rep_Revenue DESC;

Key business insights
- Bob led in 3 months: May, June and August.
- Eve led in 3 months: January, March and July.
- David led in 3 months: February, October and December.
- Charlie led in 2 months: April and September.
- Alice led in 1 month: November.
October is particularly interesting: David generated 41.82% of that month's revenue. 
This is worth investigating to understand whether a few large sales 
or a particular product category contributed to his performance.

January 2024 is incomplete, so exclude it from full-month comparisons.



## 49. Product Category Preference by Customer Type


WITH customer_category_sales AS (
    SELECT
        Customer_Type,
        Product_Category,
        COUNT(*) AS Sales_Records,
        SUM(Quantity_Sold) AS Total_Quantity,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY
        Customer_Type,
        Product_Category
),
customer_type_totals AS (
    SELECT
        Customer_Type,
        SUM(Total_Revenue) AS Customer_Type_Revenue
    FROM customer_category_sales
    GROUP BY Customer_Type
)
SELECT
    c.Customer_Type,
    c.Product_Category,
    c.Sales_Records,
    c.Total_Quantity,
    ROUND(c.Total_Revenue, 2) AS Total_Revenue,
    ROUND(
        c.Total_Revenue * 100.0 / t.Customer_Type_Revenue,
        2
    ) AS Category_Revenue_Share
FROM customer_category_sales c
JOIN customer_type_totals t
    ON c.Customer_Type = t.Customer_Type
ORDER BY
    c.Customer_Type,
    c.Total_Revenue DESC;

Important insight: New customer sales are more concentrated in Clothing, 
whereas Returning customer sales are more concentrated in Furniture.

This could help guide targeted promotions, 
although it doesn't establish why customers purchase these categories.



## 50. Average Order Value Comparison by Customer Type


SELECT
    Customer_Type,
    COUNT(*) AS Total_Sales_Records,
    SUM(Quantity_Sold) AS Total_Quantity,
    ROUND(SUM(Sales_Amount), 2) AS Total_Revenue,
    ROUND(AVG(Sales_Amount), 2) AS Average_Revenue_Per_Record,
    ROUND(AVG(Quantity_Sold), 2) AS Average_Quantity_Per_Record
FROM sales_clean
GROUP BY Customer_Type
ORDER BY Average_Revenue_Per_Record DESC;

Key findings:
1. Returning customer records generated slightly higher revenue: 2,513,006.93.
2. Returning records have a higher average revenue per record by 93.82.
3. New customer records have a higher average quantity per record: 26.16 versus 24.54.
4. Revenue is almost equally divided between both customer types.
Business recommendation: Investigate whether returning customers tend to purchase higher-value products, 
while new customers purchase more units. This could help improve product recommendations and promotional strategies.



## 51. Customer Type Revenue Ranking by Region


WITH regional_customer_sales AS (
    SELECT
        Region,
        Customer_Type,
        COUNT(*) AS Sales_Records,
        SUM(Sales_Amount) AS Total_Revenue
    FROM sales_clean
    GROUP BY Region, Customer_Type
),
ranked_sales AS (
    SELECT
        Region,
        Customer_Type,
        Sales_Records,
        Total_Revenue,
        RANK() OVER (
            PARTITION BY Region
            ORDER BY Total_Revenue DESC
        ) AS Revenue_Rank
    FROM regional_customer_sales
)
SELECT
    Region,
    Customer_Type,
    Sales_Records,
    ROUND(Total_Revenue, 2) AS Total_Revenue,
    Revenue_Rank
FROM ranked_sales
ORDER BY Region, Revenue_Rank;

Key findings
- New customers lead in East and North.
- Returning customers lead in South and West.
- North has the highest New customer revenue.
- West has the highest Returning customer revenue.
- The customer-type leader differs by region, 
suggesting regional marketing strategies could be worth testing.



## 52. Regional Revenue Share by Customer Type


WITH regional_customer_sales AS (
    SELECT
        Region,
        Customer_Type,
        SUM(Sales_Amount) AS Customer_Revenue
    FROM sales_clean
    GROUP BY Region, Customer_Type
),
regional_totals AS (
    SELECT
        Region,
        SUM(Customer_Revenue) AS Total_Regional_Revenue
    FROM regional_customer_sales
    GROUP BY Region
)
SELECT
    c.Region,
    c.Customer_Type,
    ROUND(c.Customer_Revenue, 2) AS Customer_Revenue,
    ROUND(t.Total_Regional_Revenue, 2) AS Regional_Revenue,
    ROUND(
        c.Customer_Revenue * 100.0
        / t.Total_Regional_Revenue,
        2
    ) AS Revenue_Share_Percentage
FROM regional_customer_sales c
JOIN regional_totals t
    ON c.Region = t.Region
ORDER BY
    c.Region,
    Revenue_Share_Percentage DESC;

Business insights
Region	New customers	Returning customers				Leader
East	53.90%				46.10%						New
North	55.67%				44.33%						New
South	44.92%				55.08%						Returning
West	44.21%				55.79%						Returning

Important findings:
- North has the strongest New customer revenue contribution (55.67%).
- West has the strongest Returning customer revenue contribution (55.79%).
- East and North have similar patterns.
- South and West have similar patterns.
Business recommendation: Test acquisition-focused campaigns in South and West, 
and retention-oriented campaigns in East and North. 
Evaluate the results before making larger marketing investments.


## 53. Payment Method Preference by Customer Type


WITH payment_analysis AS (
    SELECT
        Customer_Type,
        Payment_Method,
        COUNT(*) AS Sales_Records,
        SUM(Sales_Amount) AS Total_Revenue,
        SUM(Quantity_Sold) AS Total_Quantity
    FROM sales_clean
    GROUP BY
        Customer_Type,
        Payment_Method
),
customer_totals AS (
    SELECT
        Customer_Type,
        SUM(Sales_Records) AS Total_Records
    FROM payment_analysis
    GROUP BY Customer_Type
)
SELECT
    p.Customer_Type,
    p.Payment_Method,
    p.Sales_Records,
    ROUND(p.Total_Revenue, 2) AS Total_Revenue,
    p.Total_Quantity,
    ROUND(
        p.Sales_Records * 100.0 / c.Total_Records,
        2
    ) AS Record_Share_Percentage
FROM payment_analysis p
JOIN customer_totals c
    ON p.Customer_Type = c.Customer_Type
ORDER BY
    p.Customer_Type,
    p.Sales_Records DESC;

Key findings:
- New customer sales records use Bank Transfer most frequently (35.91%).
- Returning customer sales records use Credit Card most frequently (36.69%).
- Credit Card contributes the highest revenue among Returning customer records.
- Bank Transfer contributes the highest revenue among New customer records.
Business recommendation: Consider testing credit-card offers for returning customers 
and bank-transfer incentives for new customers. Measure conversion and revenue before expanding these offers.



## 54. Payment Method Revenue Contribution by Region


WITH regional_payment_sales AS (
    SELECT
        Region,
        Payment_Method,
        COUNT(*) AS Sales_Records,
        SUM(Sales_Amount) AS Payment_Revenue
    FROM sales_clean
    GROUP BY
        Region,
        Payment_Method
),
regional_totals AS (
    SELECT
        Region,
        SUM(Payment_Revenue) AS Total_Regional_Revenue
    FROM regional_payment_sales
    GROUP BY Region
)
SELECT
    p.Region,
    p.Payment_Method,
    p.Sales_Records,
    ROUND(p.Payment_Revenue, 2) AS Payment_Revenue,
    ROUND(
        p.Payment_Revenue * 100.0
        / r.Total_Regional_Revenue,
        2
    ) AS Revenue_Contribution_Percentage
FROM regional_payment_sales p
JOIN regional_totals r
    ON p.Region = r.Region
ORDER BY
    p.Region,
    Payment_Revenue DESC;

Key findings
- Credit Card dominates in East and North.
- Bank Transfer dominates in South and West.
- North has the highest Credit Card contribution (37.87%).
- South has the highest Bank Transfer contribution (37.06%).
- Cash has the lowest revenue contribution in all four regions.
Business recommendation: Investigate regional payment preferences before deciding where to offer payment incentives or improve payment infrastructure.



## 55. Sales Channel Preference by Customer Type


WITH channel_analysis AS (
    SELECT
        Customer_Type,
        Sales_Channel,
        COUNT(*) AS Sales_Records,
        SUM(Sales_Amount) AS Total_Revenue,
        SUM(Quantity_Sold) AS Total_Quantity
    FROM sales_clean
    GROUP BY
        Customer_Type,
        Sales_Channel
),
customer_totals AS (
    SELECT
        Customer_Type,
        SUM(Total_Revenue) AS Customer_Revenue
    FROM channel_analysis
    GROUP BY Customer_Type
)
SELECT
    c.Customer_Type,
    c.Sales_Channel,
    c.Sales_Records,
    ROUND(c.Total_Revenue, 2) AS Total_Revenue,
    c.Total_Quantity,
    ROUND(
        c.Total_Revenue * 100.0 / t.Customer_Revenue,
        2
    ) AS Revenue_Contribution_Percentage
FROM channel_analysis c
JOIN customer_totals t
    ON c.Customer_Type = t.Customer_Type
ORDER BY
    c.Customer_Type,
    Total_Revenue DESC;

Key findings
- New customer records generate more revenue through Online sales.
- Returning customer records generate more revenue through Retail sales.
- New customers contribute 1,282,624.01 through Online.
- Returning customers contribute 1,336,797.01 through Retail.
Business recommendation: Test online acquisition campaigns for new customers and targeted in-store promotions for returning customers. 



## 56. Monthly Sales Channel Performance


WITH monthly_channel_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        Sales_Channel,
        SUM(Sales_Amount) AS Channel_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date),
        Sales_Channel
),
monthly_totals AS (
    SELECT
        Sales_Year,
        Sales_Month,
        SUM(Channel_Revenue) AS Monthly_Revenue
    FROM monthly_channel_sales
    GROUP BY Sales_Year, Sales_Month
)
SELECT
    m.Sales_Year,
    m.Sales_Month,
    m.Sales_Channel,
    ROUND(m.Channel_Revenue, 2) AS Channel_Revenue,
    ROUND(t.Monthly_Revenue, 2) AS Monthly_Revenue,
    ROUND(
        m.Channel_Revenue * 100.0 / t.Monthly_Revenue,
        2
    ) AS Revenue_Share_Percentage
FROM monthly_channel_sales m
JOIN monthly_totals t
    ON m.Sales_Year = t.Sales_Year
    AND m.Sales_Month = t.Sales_Month
ORDER BY
    m.Sales_Year,
    m.Sales_Month,
    m.Channel_Revenue DESC;
    
    Key findings
- Online led in 7 out of 12 months.
- Retail led in 5 out of 12 months.
- July had the strongest Online contribution: 58.81%.
- November had the strongest Retail contribution: 60.32%.
- September, October, November and December all favoured Retail.
Business interpretation: Online performed more strongly during much of the first eight months, 
while Retail dominated the final four months of 2023. This is an observed pattern, not proof of seasonal behaviour.



## 57. Month-over-Month Growth by Sales Channel


WITH monthly_channel_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,
        Sales_Channel,
        SUM(Sales_Amount) AS Monthly_Revenue
    FROM sales_clean
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date),
        Sales_Channel
),
channel_growth AS (
    SELECT
        Sales_Year,
        Sales_Month,
        Sales_Channel,
        Monthly_Revenue,
        LAG(Monthly_Revenue) OVER (
            PARTITION BY Sales_Channel
            ORDER BY Sales_Year, Sales_Month
        ) AS Previous_Month_Revenue
    FROM monthly_channel_sales
)
SELECT
    Sales_Year,
    Sales_Month,
    Sales_Channel,
    ROUND(Monthly_Revenue, 2) AS Monthly_Revenue,
    ROUND(Previous_Month_Revenue, 2) AS Previous_Month_Revenue,
    ROUND(
        (Monthly_Revenue - Previous_Month_Revenue)
        * 100.0 / NULLIF(Previous_Month_Revenue, 0),
        2
    ) AS MoM_Growth_Percentage
FROM channel_growth
ORDER BY
    Sales_Year,
    Sales_Month,
    Sales_Channel;
    
- Online experienced a strong recovery in October (+29.25%).
- Retail had its biggest monthly increase in August (+38.01%).
- Both channels declined in December, but Retail fell more sharply.
- Online showed larger month-to-month fluctuations in several periods.
Important: January 2024's declines of -93.76% and 
-96.14% are misleading because January 2024 has only three sales records. 
Exclude it from normal monthly comparisons.



## 58. Online vs Retail Revenue Gap Analysis


WITH monthly_channel_comparison AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        MONTH(Sale_Date) AS Sales_Month,

        SUM(CASE
            WHEN Sales_Channel = 'Online'
            THEN Sales_Amount ELSE 0
        END) AS Online_Revenue,

        SUM(CASE
            WHEN Sales_Channel = 'Retail'
            THEN Sales_Amount ELSE 0
        END) AS Retail_Revenue

    FROM sales_clean
    WHERE YEAR(Sale_Date) = 2023
    GROUP BY
        YEAR(Sale_Date),
        MONTH(Sale_Date)
)
SELECT
    Sales_Year,
    Sales_Month,
    ROUND(Online_Revenue, 2) AS Online_Revenue,
    ROUND(Retail_Revenue, 2) AS Retail_Revenue,

    CASE
        WHEN Online_Revenue > Retail_Revenue THEN 'Online'
        WHEN Retail_Revenue > Online_Revenue THEN 'Retail'
        ELSE 'Equal'
    END AS Leading_Channel,

    ROUND(
        ABS(Online_Revenue - Retail_Revenue), 2
    ) AS Revenue_Gap,

    ROUND(
        ABS(Online_Revenue - Retail_Revenue)
        * 100.0 / (Online_Revenue + Retail_Revenue),
        2
    ) AS Gap_Percentage

FROM monthly_channel_comparison
ORDER BY Sales_Year, Sales_Month;

Key findings
- Largest Online advantage: January — 70,202.82.
- Largest Retail advantage: November — 96,479.26.
- Closest competition: March — only 780.37 difference.
- Largest percentage gap: November — 20.64%.
- Online led in 7 months; Retail led in 5 months.
Business recommendation: Investigate what drove Retail's strong performance in September–November. 
Compare product categories, discounts and sales representatives during those months.



## 59. Category Revenue Growth by Quarter


WITH quarterly_category_sales AS (
    SELECT
        YEAR(Sale_Date) AS Sales_Year,
        QUARTER(Sale_Date) AS Sales_Quarter,
        Product_Category,
        SUM(Sales_Amount) AS Quarterly_Revenue
    FROM sales_clean
    WHERE YEAR(Sale_Date) = 2023
    GROUP BY
        YEAR(Sale_Date),
        QUARTER(Sale_Date),
        Product_Category
),
category_growth AS (
    SELECT
        Sales_Year,
        Sales_Quarter,
        Product_Category,
        Quarterly_Revenue,
        LAG(Quarterly_Revenue) OVER (
            PARTITION BY Product_Category
            ORDER BY Sales_Year, Sales_Quarter
        ) AS Previous_Quarter_Revenue
    FROM quarterly_category_sales
)
SELECT
    Sales_Year,
    Sales_Quarter,
    Product_Category,
    ROUND(Quarterly_Revenue, 2) AS Quarterly_Revenue,
    ROUND(Previous_Quarter_Revenue, 2) AS Previous_Quarter_Revenue,
    ROUND(
        (Quarterly_Revenue - Previous_Quarter_Revenue)
        * 100.0 / NULLIF(Previous_Quarter_Revenue, 0),
        2
    ) AS QoQ_Growth_Percentage
FROM category_growth
ORDER BY
    Product_Category,
    Sales_Quarter;

Important findings:
1. Food had the strongest Q4 growth, increasing 22% compared with Q3.
2. Furniture experienced the sharpest decline, falling 26.49% in Q3, followed by a 14.61% recovery in Q4.
3. Clothing recovered in Q3 and continued growing in Q4.
4. Electronics had relatively moderate quarter-to-quarter movement.
These patterns can help identify which categories need closer investigation, 
but one year of data is not enough to establish a recurring seasonal trend.



## 60. Product Revenue Pareto Analysis (80/20 Rule)

WITH product_revenue AS (
    SELECT
        Product_ID,
        SUM(Sales_Amount) AS Total_Product_Revenue
    FROM sales_clean
    GROUP BY Product_ID
),

ranked_products AS (
    SELECT
        Product_ID,
        Total_Product_Revenue,

        ROW_NUMBER() OVER (
            ORDER BY Total_Product_Revenue DESC
        ) AS Product_Rank,

        SUM(Total_Product_Revenue) OVER (
            ORDER BY Total_Product_Revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS Cumulative_Revenue,

        SUM(Total_Product_Revenue) OVER () AS Overall_Revenue

    FROM product_revenue
)

SELECT
    Product_ID,
    ROUND(Total_Product_Revenue, 2) AS Product_Revenue,
    Product_Rank,
    ROUND(Cumulative_Revenue, 2) AS Cumulative_Revenue,

    ROUND(
        Cumulative_Revenue * 100 / Overall_Revenue,
        2
    ) AS Cumulative_Revenue_Percentage,

    CASE
        WHEN (Cumulative_Revenue - Total_Product_Revenue)
             < Overall_Revenue * 0.80
        THEN 'Products contributing to first 80%'
        ELSE 'Remaining products'
    END AS Product_Contribution_Group

FROM ranked_products
ORDER BY Product_Rank;

Key insights:
- Food had the strongest Q4 recovery, growing 22%.
- Furniture experienced the sharpest decline in Q3, falling 26.49%, followed by a 14.61% recovery in Q4.
- Clothing declined in Q2 but recovered in both following quarters.
- Electronics had relatively moderate changes after its Q2 growth.
Business recommendation: Investigate what drove Food's strong Q4 performance and whether similar strategies could help other categories.



## 61. Pareto analysis within each product category

WITH product_category_revenue AS (
    SELECT
        Product_Category,
        Product_ID,
        SUM(Sales_Amount) AS Product_Revenue
    FROM sales_clean
    GROUP BY
        Product_Category,
        Product_ID
),

pareto_analysis AS (
    SELECT
        Product_Category,
        Product_ID,
        Product_Revenue,

        ROW_NUMBER() OVER (
            PARTITION BY Product_Category
            ORDER BY Product_Revenue DESC
        ) AS Product_Rank,

        SUM(Product_Revenue) OVER (
            PARTITION BY Product_Category
            ORDER BY Product_Revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS Cumulative_Revenue,

        SUM(Product_Revenue) OVER (
            PARTITION BY Product_Category
        ) AS Category_Total_Revenue

    FROM product_category_revenue
)

SELECT
    Product_Category,
    Product_ID,
    ROUND(Product_Revenue, 2) AS Product_Revenue,
    Product_Rank,
    ROUND(Cumulative_Revenue, 2) AS Cumulative_Revenue,

    ROUND(
        Cumulative_Revenue * 100.0 /
        Category_Total_Revenue,
        2
    ) AS Cumulative_Percentage,

    CASE
        WHEN Cumulative_Revenue * 100.0 /
             Category_Total_Revenue <= 80
        THEN 'First 80% Products'
        WHEN (Cumulative_Revenue - Product_Revenue)
             * 100.0 / Category_Total_Revenue < 80
        THEN '80% Threshold Product'
        ELSE 'Remaining Products'
    END AS Pareto_Group

FROM pareto_analysis
ORDER BY
    Product_Category,
    Product_Rank;
    
    Key findings:
- Product 1089 is the strongest individual product among the four category leaders.
- Furniture's top product contributes 3.82% of its category revenue.
- No single product dominates its category.
- The top three products contribute less than 9% in every category.
One important distinction: you've shared only the first three rows per category. 
We need the complete output to determine exactly how many products make up the first 80%.
    