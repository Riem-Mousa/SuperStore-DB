USE Dataset_DB;
GO

SELECT *
FROM dbo.[Central_Region$]

-----------------------------------------------------------------------------------------------------------
INSERT INTO DIM_Customers(CustomerID,CustomerName,Segment)
SELECT DISTINCT 
 [Customer ID],
 [Customer Name],
 Segment 
FROM dbo.[Central_Region$];

SELECT COUNT(*) AS TotalCustomers
FROM DIM_Customers

SELECT CustomerID,COUNT(*)
FROM DIM_Customers
GROUP BY CustomerID 
HAVING COUNT(*) > 1
-----------------------------------------------------------------------------------------------------------
INSERT INTO DIM_Products(ProductID,ProductName,Category,Subcategory)
SELECT DISTINCT 
 [Product ID],
 [Product Name],
 Category,
 [Sub-Category]
FROM dbo.[Central_Region$];

---------------------------------
SELECT
    [Product ID],
    COUNT(*) AS DuplicatedRows
FROM
(
   -- Sub-Query --
    SELECT DISTINCT
        [Product ID],
        [Product Name],
        Category,
        [Sub-Category]
    FROM dbo.[Central_Region$]
) AS Duplicted_Products
GROUP BY [Product ID]
HAVING COUNT(*) > 1;


SELECT COUNT(*) AS TotalProducts
FROM DIM_Products

SELECT ProductID,COUNT(*) 
FROM DIM_Products
GROUP BY ProductID
Having COUNT(*) > 1

SELECT ProductKey,COUNT(*) 
FROM DIM_Products
GROUP BY ProductKey
Having COUNT(*) > 1
-----------------------------------------------------------------------------------------------
INSERT INTO DIM_Locations(Country,City,State,Region,PostalCode)
SELECT DISTINCT 
Country,
City,
State,
Region,
[Postal Code]
FROM dbo.[Central_Region$]

SELECT COUNT(*) AS TotalLocations
FROM DIM_Locations

SELECT LocationID,COUNT(*) 
FROM DIM_Locations
GROUP BY LocationID
Having COUNT(*) > 1
-----------------------------------------------------------------------
INSERT INTO DIM_Date (DateID, FullDate, Day, Month, MonthName, Quarter, Year)
SELECT DISTINCT 
CONVERT(INT,CONVERT(CHAR(8),AllDates.FullDate,112)),
AllDates.FullDate,
DAY(AllDates.FullDate),
MONTH(AllDates.FullDate),
DATENAME(MONTH,AllDates.FullDate),
DATEPART(QUARTER,AllDates.FullDate),
YEAR(AllDates.FullDate)

FROM (
 SELECT [Order Date] AS FullDate
 FROM dbo.[Central_Region$]

 UNION

 SELECT [Ship Date] AS FullDate
 FROM dbo.[Central_Region$]

) AS AllDates
WHERE AllDates.FullDate IS NOT NULL 

SELECT COUNT(*) AS TotalDates
FROM DIM_Date

SELECT DateID,COUNT(*) 
FROM DIM_Date
GROUP BY DateID
Having COUNT(*) > 1
-----------------------------------------------------------------------------------------------------------
INSERT INTO DIM_ShipMode(ShipMode)
SELECT DISTINCT 
 [Ship Mode]
FROM dbo.[Central_Region$];

SELECT COUNT(*) AS TotalShipModes
FROM DIM_ShipMode

SELECT ShipModeID,COUNT(*) 
FROM  DIM_ShipMode
GROUP BY ShipModeID
Having COUNT(*) > 1


SELECT DISTINCT [Ship Mode] FROM dbo.[Central_Region$]
-----------------------------------------------------------------------------------------------------------
INSERT INTO Fact_Orders (
    ROWID,
    OrderID,
    OrderDate,
    ShipDate,
    CustomerID,
    ProductKey,
    LocationID,
    ShipModeID
)
SELECT 
    ROW_NUMBER() OVER (ORDER BY Src.[Order ID]),
    Src.[Order ID],
    Src.[Order Date],
    Src.[Ship Date],
    C.CustomerID,
    P.ProductKey,
    L.LocationID,
    SM.ShipModeID
FROM dbo.[Central_Region$] AS Src

JOIN DIM_Customers AS C
    ON Src.[Customer ID] = C.CustomerID
JOIN DIM_Products AS P
    ON Src.[Product ID] = P.ProductID
JOIN DIM_Locations AS L
    ON Src.[City] = L.City
    AND Src.[State] = L.State
    AND Src.[Region] = L.Region
JOIN DIM_ShipMode AS SM
    ON Src.[Ship Mode] = SM.ShipMode

SELECT COUNT(*) AS TotalOrders
FROM Fact_Orders

SELECT ROWID,COUNT(*) 
FROM Fact_Orders
GROUP BY ROWID
Having COUNT(*) > 1
-----------------------------------------------------------------------------------------------------------


