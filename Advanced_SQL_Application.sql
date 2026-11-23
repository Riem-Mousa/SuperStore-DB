
SELECT *
FROM dbo.[Central_Region$];

SELECT 
OrderID,Sales,
CASE
 WHEN Sales >= 500 THEN 'High'
 WHEN Sales >= 200 THEN 'Medium'
 ELSE 'Low'
 END AS SalesCategory
FROM Fact_Orders