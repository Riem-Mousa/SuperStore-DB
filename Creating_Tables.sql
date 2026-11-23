-- Ensuring Set 's imported successfully 
USE Dataset_DB;
GO

SELECT *
FROM dbo.[Central_Region$];

-- Ensuring Data types

EXEC sp_help 'dbo.Central_Region$';

-- changing Postal Code and ROW ID Columns
ALTER TABLE dbo.[Central_Region$]
ALTER COLUMN [Row ID] INT;

ALTER TABLE dbo.[Central_Region$]
ALTER COLUMN [Postal Code] VARCHAR(20);

-- Creating Dimensions 
-- 1) DIM Customers 
CREATE TABLE DIM_Customers (
    CustomerID NVARCHAR(50) PRIMARY KEY,
    Customer_Name NVARCHAR(100),
    Segment NVARCHAR(50)
);

EXEC sp_rename 'DIM_Customers.Customer_Name','CustomerName','COLUMN'

-- 2) DIM Products
CREATE TABLE DIM_Products(
ProductID NVARCHAR(50) PRIMARY KEY, 
ProductName NVARCHAR(100) ,
Category NVARCHAR(100),
Subcategory NVARCHAR(100)
);

ALTER TABLE DIM_Products
ALTER COLUMN ProductName NVARCHAR(500);

-- 3) DIM Locations
CREATE TABLE DIM_Locations(
LocationID INT IDENTITY(1,1) PRIMARY KEY, 
Country NVARCHAR(100) ,
City NVARCHAR(100),
State NVARCHAR(100),
Region NVARCHAR(50),
PostalCode NVARCHAR(20)
);

-- 4) DIM Date

CREATE TABLE DIM_Date(
DateID INT PRIMARY KEY,
FullDate Date,
Day INT,
Month INT,
MonthName  NVARCHAR(20),
Quater INT,
Year INT
);

EXEC sp_rename 'DIM_Date.Quater','Quarter','COLUMN'


-- 5) DIM Shipmode

CREATE TABLE DIM_ShipMode (
    ShipModeID INT IDENTITY(1,1) PRIMARY KEY,
    ShipMode NVARCHAR(50)
);



-- 6) Fact Table 
CREATE TABLE Fact_Orders (
ROWID INT PRIMARY KEY,
OrderID NVARCHAR(50),
OrderDate Date,
ShipDate Date,

CustomerID NVARCHAR(50),
ProductID NVARCHAR(50),
LocationID INT,
ShipModeID INT,

FOREIGN KEY (CustomerID) REFERENCES DIM_Customers(CustomerID),
FOREIGN KEY (ProductID) REFERENCES DIM_Products(ProductID),
FOREIGN KEY (LocationID) REFERENCES DIM_Locations(LocationID),
FOREIGN KEY (ShipModeID) REFERENCES DIM_ShipMode(ShipModeID)
);

ALTER TABLE Fact_Orders
ADD
    Sales DECIMAL(10,2),
    Quantity INT,
    Discount DECIMAL(5,2),
    Profit DECIMAL(10,2);

-------------------------------------------------------
SELECT name
FROM sys.foreign_keys
WHERE parent_object_id = OBJECT_ID('Fact_Orders')
AND referenced_object_id = OBJECT_ID('DIM_Products');

ALTER TABLE Fact_Orders
DROP CONSTRAINT FK__Fact_Orde__Produ__35BCFE0A;

ALTER TABLE DIM_Products
DROP CONSTRAINT PK__DIM_Prod__B40CC6EDF29AE7C2;

ALTER TABLE DIM_Products
ADD ProductKey INT IDENTITY(1,1) PRIMARY KEY;

EXEC sp_help 'DIM_Products';

ALTER TABLE Fact_Orders
ADD ProductKey INT NOT NULL

ALTER TABLE Fact_Orders
ADD CONSTRAINT FK_PRIMARYKEY FOREIGN KEY  (ProductKey) REFERENCES DIM_Products (ProductKey)

ALTER TABLE Fact_Orders
DROP COLUMN ProductID;

-- Sub-Query raises an 512 Error 
UPDATE F
SET
    F.Sales = S.Sales,
    F.Quantity = S.Quantity,
    F.Discount = S.Discount,
    F.Profit = S.Profit
FROM Fact_Orders F
JOIN DIM_Products P
    ON F.ProductKey = P.ProductKey
JOIN dbo.[Central_Region$] S
    ON F.OrderID = S.[Order ID]
    AND P.ProductID = S.[Product ID];

ALTER TABLE Fact_Orders
ADD DateID INT

ALTER TABLE Fact_Orders
ADD ShipDateID INT

ALTER TABLE Fact_Orders
ADD FOREIGN KEY (DateID)
REFERENCES DIM_Date(DateID)

ALTER TABLE Fact_Orders
ADD CONSTRAINT FK_Fact_ShipDate
FOREIGN KEY (ShipDateID)
REFERENCES DIM_Date(DateID)


UPDATE F
SET F.DateID = D.DateID
FROM Fact_Orders F
JOIN DIM_Date D
ON F.OrderDate = D.FullDate;

UPDATE F
SET F.ShipDateID = D.DateID
FROM Fact_Orders F
JOIN DIM_Date D
    ON F.ShipDate = D.FullDate;

-------------------------------------------------------