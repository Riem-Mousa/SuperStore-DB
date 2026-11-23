
SELECT *
FROM dbo.[Central_Region$]

--  Which states generate the highest sales? -- 
SELECT 
    L.State ,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders F
JOIN DIM_Locations L
   ON F.LocationID = L.LocationID
GROUP BY L.State
ORDER BY TotalSales DESC;
------------------------------------------------
-- Which cities are most profitable? -- 
SELECT
    L.City,
    SUM(F.Profit) AS TotalProfit
FROM Fact_Orders F
JOIN DIM_Locations L
    ON F.LocationID = L.LocationID
GROUP BY L.City
ORDER BY TotalProfit DESC;
------------------------------------------------
-- Which customer segment performs best? -- 
SELECT
    C.Segment,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders F
JOIN DIM_Customers C
    ON F.CustomerID = C.CustomerID
GROUP BY C.Segment
ORDER BY TotalSales DESC;
------------------------------------------------
-- What are the monthly sales trends? -- 
SELECT
    D.Year,D.MonthName,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders F
JOIN DIM_Date D
    ON F.DateID = D.DateID
GROUP BY D.Year, D.MonthName
ORDER BY D.Year, MIN(D.Month)
------------------------------------------------
-- Which product categories receive the highest discounts?  -- 
SELECT
    P.Category,
    SUM(F.Discount) AS TotalDiscount
FROM Fact_Orders F
JOIN DIM_Products P
    ON F.ProductKey = P.ProductKey
GROUP BY P.Category
ORDER BY TotalDiscount DESC
------------------------------------------------
-- Products with profit higher than average -- 
SELECT 
F.OrderID,
F.ProductKey,
P.ProductName,
F.Sales
FROM Fact_Orders AS F
JOIN DIM_Products AS P
    ON F.ProductKey = P.ProductKey
WHERE Sales > (
  SELECT AVG(Sales)
  FROM Fact_Orders 
)
  Order BY F.Sales DESC
--------------------------------------------------
-- KPIs -- 
SELECT
    SUM(Sales) AS TotalSales,
    MAX(Sales) AS MaximumSales,
    SUM(Profit) AS TotalProfit,
    AVG(Discount) AS AVG_Discount,
    AVG(Profit) AS AverageProfit,
    AVG(Discount) * 100 AS AVG_DiscountPercentage

FROM Fact_Orders;
--------------------------------------------------
-- Profit Margin -- 
 SELECT
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit,
    SUM(Profit) / NULLIF(SUM(Sales), 0)  * 100 AS ProfitMargin
FROM Fact_Orders;
