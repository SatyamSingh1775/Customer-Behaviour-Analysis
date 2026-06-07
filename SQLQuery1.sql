Create database data_analysis_project;
use data_analysis_project;

Select * From customer1_shopping_behavior

--1 Which category generate the Highest Revenue 

Select category,
Round(Sum(purchase_amount),2) as Highest_revenue
from customer1_shopping_behavior
group by Category
Order by Highest_revenue Desc;

-- 2 Are discount actually incresing the purchase value 

Select discount_applied,
Round(Sum(purchase_amount),2) as total_revenue,
Round(Avg(purchase_amount),2) as avg_purchase
From customer1_shopping_behavior
Group by discount_applied;

-- 3 What is the Total revenue genrated by the Male and the female 
Select gender,
Round(Sum(purchase_amount),2) as total_revenue
From customer1_shopping_behavior
Group by gender;

--4 Which Customer used a discount but still spend more than teh average Purchase amount 

Select customer_id, purchase_amount, discount_applied
from customer1_shopping_behavior
Where discount_applied = 1 and 
purchase_amount > (Select Avg(purchase_amount) From
customer1_shopping_behavior);


-- --5. Which are the top/bottom 5 
-- products with the highest average review rating.

Select Top 5 Item_purchased,
Round(Avg(review_rating),2) as highest_rating 
From customer1_shopping_behavior
Group by Item_purchased
Order by highest_rating desc;

-- Lowrst 5 

Select Top 5 Item_purchased,
Round(Avg(review_rating),2) as lowest_rating 
From customer1_shopping_behavior
Group by Item_purchased
Order by lowest_rating asc;


-- 6 Average Price in the Standard vs the Express shiping 
Select shipping_type,
Count(DISTINCT customer_id) as order_place,
Round(Avg(purchase_amount),2) as Average_Purchase,
Round(Sum(purchase_amount),2) as Total_Revenue
From customer1_shopping_behavior
Group by shipping_type
Order by Total_Revenue;

-- 7 Do subscribed Customer Spend more 
-- Compare the Average speed and the Total Revenue btw subscriver and the Non subscriber 

Select subscription_status,
Count(customer_id) as users,
Round(Avg(purchase_amount),2) as Average_Purchase,
Round(Sum(purchase_amount),2) as Total_Revenue
from customer1_shopping_behavior
Group by subscription_status
Order by total_revenue;


-- 8 Top 5 Product with the Highest Discount Usage 

Select item_purchased,
Count(item_purchased) as Total_no_of_item_sold,
Count(Case When discount_applied =  1 Then 1 End) as Number_of_times_sold_when_disocunt_applied,
Count(Case When discount_applied = 1 then 1 End) * 100.0 / Count(*) as discount_percent
From customer1_shopping_behavior
Group by item_purchased
Order by discount_percent;

-- 9 Segment Customer into the New, Returning ,loyal based on their 
-- total No of the previous purchase and show the Count of the eac segment 

Select * From customer1_shopping_behavior;

Select 
   Case 
     WHen previous_purchases = '0' Then 'New Customer'
     WHen previous_purchases Between 1 And 15 then 'Returning Customer'
     Else 'Loyal Customer'
ENd as Customer_segment,
Count(*) as Customer_Count 
From customer1_shopping_behavior
Group by Case 
     WHen previous_purchases = '0' Then 'New Customer'
     WHen previous_purchases Between 1 And 15 then 'Returning Customer'
     Else 'Loyal Customer'
ENd 

--10 What are the Top 3 Most Purchased Product with in the each category 

With Cte as (
Select category, item_purchased, 
Count(item_purchased) as most_purchases,
Rank() Over(Partition by Category Order by Count(item_purchased) Desc) as RNK
From customer1_shopping_behavior
Group by category, item_purchased
)

Select * from Cte
Where RNK<=3;


-- 11 WHat are the Revenue Countibution For the Each age group

Select 
   Case 
    When age Between 18 and 25 Then '18-25'
    WHEN Age BETWEEN 26 AND 35 THEN '26-35'
	WHEN Age BETWEEN 36 AND 50 THEN '35-50'
    Else '51+'
End as age_group,
Round(Sum(purchase_amount),2) as Total_Revenue
From customer1_shopping_behavior
Group by Case 
    When age Between 18 and 25 Then '18-25'
    WHEN Age BETWEEN 26 AND 35 THEN '26-35'
	WHEN Age BETWEEN 36 AND 50 THEN '35-50'
    Else '51+'
End


-- 12 Are Customer Who are Repeat Buyer(More than 5 Previous Purchases) 
-- are likely to be subcribe

Select * From customer1_shopping_behavior;

Select 
  Case 
    When previous_purchases > 5 then 'Repeat Buyer'
    Else 'Normal Buyer'
    End as 'Customer Type',
    subscription_status,
    Count(*) as customer_count,
    Count(*) *100.0 / sum(Count(*)) Over (Partition by  Case 
    When previous_purchases > 5 then 'Repeat Buyer'
    Else 'Normal Buyer'
    End 
    ) as Percents
From customer1_shopping_behavior
GROUP BY CASE 
		WHEN previous_purchases > 5 THEN 'Repeat Buyers'
		ELSE 'Normal Buyers'
	END,subscription_status

SELECT
	CASE 
		WHEN previous_purchases > 5 THEN 'Repeat Buyers'
		ELSE 'Normal Buyers'
	END AS customer_type,
	subscription_status,
	COUNT(*) AS customer_count,
	COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY CASE 
										WHEN previous_purchases > 5 THEN 'Repeat Buyers'
										ELSE 'Normal Buyers'
									END
									) AS percents

FROM customer1_shopping_behavior
GROUP BY CASE 
		WHEN previous_purchases > 5 THEN 'Repeat Buyers'
		ELSE 'Normal Buyers'
	END,subscription_status
