--  Validation  --

SELECT COUNT(*) AS MissingCustomers
FROM dbo.[Central_Region$] S
LEFT JOIN DIM_Customers C
    ON S.[Customer ID] = C.CustomerID
WHERE C.CustomerID IS NULL;
-----------------------------------------------------
SELECT COUNT(*) AS MissingProducts
FROM dbo.[Central_Region$] S
LEFT JOIN DIM_Products P
    ON S.[Product ID] = P.ProductID
WHERE P.ProductID IS NULL;
-----------------------------------------------------
SELECT COUNT(*) AS MissingLocations
FROM dbo.[Central_Region$] S
LEFT JOIN DIM_Locations L
    ON S.[Postal Code] = L.PostalCode
WHERE L.PostalCode IS NULL;
-----------------------------------------------------
SELECT COUNT(*) AS MissingShipModes
FROM dbo.[Central_Region$] S
LEFT JOIN DIM_ShipMode SM
    ON S.[Ship Mode] = SM.ShipMode
WHERE SM.ShipMode IS NULL;