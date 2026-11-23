-- Highest State in Sales --
SELECT TOP 1
    L.State ,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders F
JOIN DIM_Locations L
   ON F.LocationID = L.LocationID
GROUP BY L.State
ORDER BY TotalSales DESC
----------------------------------------------
-- Highest City in Profit --
SELECT TOP 1
    L.City,
    SUM(F.Profit) AS TotalProfit
FROM Fact_Orders AS F
JOIN DIM_Locations AS L
    ON F.LocationID = L.LocationID
GROUP BY L.City
ORDER BY TotalProfit DESC
----------------------------------------------
-- Highest Product in Sales --
SELECT TOP 1
    P.Category,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders AS F
JOIN DIM_Products AS P
    ON F.ProductKey = P.ProductKey
GROUP BY P.Category
ORDER BY TotalSales DESC
----------------------------------------------
-- Top Customer with respect to Sales --
SELECT TOP 1
    C.CustomerID,
    C.CustomerName,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders AS F
JOIN DIM_Customers AS C
    ON F.CustomerID = C.CustomerID
GROUP BY C.CustomerID, C.CustomerName
ORDER BY TotalSales DESC;
----------------------------------------------
-- Top ship Mode in AVG_Sales --
SELECT TOP 1
    S.ShipMode,
    AVG(F.Sales) AS AverageSales
FROM Fact_Orders AS F
JOIN DIM_ShipMode AS S
    ON F.ShipModeID = S.ShipModeID
GROUP BY S.ShipMode
ORDER BY AverageSales DESC;
----------------------------------------------
-- Top Month in sales --
SELECT TOP 1
    D.Year,
    D.MonthName,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders AS F
JOIN DIM_Date AS D
    ON F.DateID = D.DateID
GROUP BY D.Year, D.MonthName
ORDER BY TotalSales DESC;
----------------------------------------------
-- Products Cause Losses --
SELECT
    P.ProductName,P.ProductID,
    SUM(F.Profit) AS TotalProfit
FROM Fact_Orders AS F
JOIN DIM_Products AS P
    ON F.ProductKey = P.ProductKey
GROUP BY P.ProductKey, P.ProductName,P.ProductID
HAVING SUM(F.Profit) < 0
ORDER BY TotalProfit
----------------------------------------------
-- States Cause Losses --
SELECT
    L.State,
    SUM(F.Profit) AS TotalProfit
FROM Fact_Orders AS F
JOIN DIM_Locations AS L
    ON F.LocationID = L.LocationID
GROUP BY L.State
HAVING SUM(F.Profit) < 0
ORDER BY TotalProfit;
----------------------------------------------
-- Profit Marign Per Category --
SELECT
    P.Category,
    SUM(F.Sales) AS TotalSales,
    SUM(F.Profit) AS TotalProfit,
    ( SUM(F.Profit) / NULLIF(SUM(F.Sales), 0) ) * 100 AS ProfitMargin
FROM Fact_Orders AS F
JOIN DIM_Products AS P
    ON F.ProductKey = P.ProductKey
GROUP BY P.Category
ORDER BY ProfitMargin DESC;
----------------------------------------------
-- Monthly Sales Growth --
WITH MonthlySales AS
(
    SELECT
        D.Year,
        D.Month,
        D.MonthName,
        SUM(F.Sales) AS TotalSales
    FROM Fact_Orders F
    JOIN DIM_Date D
        ON F.DateID = D.DateID
    GROUP BY
        D.Year,
        D.Month,
        D.MonthName
)

SELECT
    Year,
    Month,
    MonthName,
    TotalSales,
    LAG(TotalSales) OVER (ORDER BY Year, Month) AS PreviousMonthSales,

    TotalSales - LAG(TotalSales) OVER (ORDER BY Year, Month)
        AS SalesDifference,

    (
        (TotalSales - LAG(TotalSales) OVER (ORDER BY Year, Month))
        / NULLIF(LAG(TotalSales) OVER (ORDER BY Year, Month), 0)
    ) * 100 AS GrowthPercentage

FROM MonthlySales
ORDER BY Year, Month
----------------------------------------------
-- Highest Category in Sales
SELECT TOP 1
    P.Category,
    SUM(F.Sales) AS TotalSales
FROM Fact_Orders F
JOIN DIM_Products P
    ON F.ProductKey = P.ProductKey
GROUP BY P.Category
ORDER BY TotalSales DESC




