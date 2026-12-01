USE BikeStoreDW;
GO
DROP VIEW IF EXISTS dbo.vw_SalesDetail;
DROP VIEW IF EXISTS dbo.vw_ReturnDetail;
DROP VIEW IF EXISTS dbo.vw_InventoryDetail;
GO

CREATE VIEW dbo.vw_SalesDetail
AS
SELECT
    s.Sale_ID,
    d.[Date]      AS SaleDate,
    d.[Year]      AS SaleYear,
    d.MonthNumber,
    d.MonthName,
    d.[Quarter],
    c.Customer_ID,
    c.Customer_Age,
    c.Customer_Gender,
    c.Age_Group,
    b.Bike_Model,
    b.Estimated_Unit_Cost,
    st.Store_Location,
    sp.Salesperson_ID,
    sp.Salesperson_Name,
    sp.Commission_Rate,
    p.Payment_Method,
    s.UnitPrice,
    s.Quantity,
    s.TotalSales,
    s.TotalSales - (b.Estimated_Unit_Cost * s.Quantity) AS EstimatedProfit,
    s.TotalSales * sp.Commission_Rate AS CommissionAmount
FROM dbo.FactSales AS s
JOIN dbo.DimDate        AS d  ON d.DateKey = s.DateKey
JOIN dbo.DimCustomer    AS c  ON c.CustomerKey = s.CustomerKey
JOIN dbo.DimBike        AS b  ON b.BikeKey = s.BikeKey
JOIN dbo.DimStore       AS st ON st.StoreKey = s.StoreKey
JOIN dbo.DimSalesperson AS sp ON sp.SalespersonKey = s.SalespersonKey
JOIN dbo.DimPayment     AS p  ON p.PaymentKey = s.PaymentKey;
GO

CREATE VIEW dbo.vw_ReturnDetail
AS
SELECT
    r.Return_ID,
    r.Sale_ID,
    d.[Date]      AS ReturnDate,
    d.[Year]      AS ReturnYear,
    d.MonthName   AS ReturnMonth,
    b.Bike_Model,
    st.Store_Location,
    r.ReturnedQuantity,
    r.RefundAmount,
    r.ReturnReason,
    s.TotalSales  AS OriginalSaleAmount,
    s.Quantity    AS OriginalQuantity
FROM dbo.FactReturns AS r
JOIN dbo.FactSales AS s  ON s.Sale_ID = r.Sale_ID
JOIN dbo.DimDate   AS d  ON d.DateKey = r.ReturnDateKey
JOIN dbo.DimBike   AS b  ON b.BikeKey = r.BikeKey
JOIN dbo.DimStore  AS st ON st.StoreKey = r.StoreKey;
GO

CREATE VIEW dbo.vw_InventoryDetail
AS
SELECT
    d.[Date]       AS SnapshotDate,
    d.[Year]       AS SnapshotYear,
    d.MonthNumber,
    st.Store_Location,
    b.Bike_Model,
    i.OpeningStock,
    i.UnitsPurchased,
    i.UnitsSold,
    i.ClosingStock
FROM dbo.FactInventory AS i
JOIN dbo.DimDate  AS d  ON d.DateKey = i.SnapshotDateKey
JOIN dbo.DimStore AS st ON st.StoreKey = i.StoreKey
JOIN dbo.DimBike  AS b  ON b.BikeKey = i.BikeKey;
GO


SELECT COUNT(*) AS TotalOrders, SUM(Quantity) AS UnitsSold, SUM(TotalSales) AS TotalRevenue, AVG(TotalSales) AS AvgOrderValue
FROM dbo.FactSales;
GO

SELECT d.[Year], SUM(f.TotalSales) AS Revenue, SUM(f.Quantity) AS Units, COUNT(*) AS Orders
FROM dbo.FactSales f
JOIN dbo.DimDate d ON d.DateKey = f.DateKey
GROUP BY d.[Year]
ORDER BY d.[Year];
GO

SELECT d.[Year], d.MonthNumber, d.MonthName, SUM(f.TotalSales) AS Revenue
FROM dbo.FactSales f
JOIN dbo.DimDate d ON d.DateKey = f.DateKey
GROUP BY d.[Year], d.MonthNumber, d.MonthName
ORDER BY d.[Year], d.MonthNumber;
GO

SELECT d.IsWeekend, COUNT(*) AS Orders, SUM(f.TotalSales) AS Revenue, AVG(f.TotalSales) AS AvgOrderValue
FROM dbo.FactSales f
JOIN dbo.DimDate d ON d.DateKey = f.DateKey
GROUP BY d.IsWeekend;
GO

SELECT b.Bike_Model, SUM(f.Quantity) AS UnitsSold, SUM(f.TotalSales) AS Revenue, AVG(f.UnitPrice) AS AvgUnitPrice
FROM dbo.FactSales f
JOIN dbo.DimBike b ON b.BikeKey = f.BikeKey
GROUP BY b.Bike_Model
ORDER BY Revenue DESC;
GO

SELECT st.Store_Location, COUNT(*) AS Orders, SUM(f.Quantity) AS UnitsSold, SUM(f.TotalSales) AS Revenue
FROM dbo.FactSales f
JOIN dbo.DimStore st ON st.StoreKey = f.StoreKey
GROUP BY st.Store_Location
ORDER BY Revenue DESC;
GO

SELECT p.Payment_Method, COUNT(*) AS Orders, SUM(f.TotalSales) AS Revenue
FROM dbo.FactSales f
JOIN dbo.DimPayment p ON p.PaymentKey = f.PaymentKey
GROUP BY p.Payment_Method
ORDER BY Revenue DESC;
GO

SELECT TOP 10 sp.Salesperson_Name, COUNT(*) AS Orders, SUM(f.TotalSales) AS Revenue
FROM dbo.FactSales f
JOIN dbo.DimSalesperson sp ON sp.SalespersonKey = f.SalespersonKey
GROUP BY sp.Salesperson_Name
ORDER BY Revenue DESC;
GO

SELECT c.Age_Group, c.Customer_Gender, COUNT(*) AS Orders, SUM(f.TotalSales) AS Revenue
FROM dbo.FactSales f
JOIN dbo.DimCustomer c ON c.CustomerKey = f.CustomerKey
GROUP BY c.Age_Group, c.Customer_Gender
ORDER BY Revenue DESC;
GO

SELECT b.Bike_Model, SUM(r.ReturnedQuantity) AS UnitsReturned, SUM(r.RefundAmount) AS RefundAmount
FROM dbo.FactReturns r
JOIN dbo.DimBike b ON b.BikeKey = r.BikeKey
GROUP BY b.Bike_Model
ORDER BY UnitsReturned DESC;
GO

SELECT ReturnReason, COUNT(*) AS ReturnCount, SUM(RefundAmount) AS Refunded
FROM dbo.FactReturns
GROUP BY ReturnReason
ORDER BY ReturnCount DESC;
GO

SELECT Feedback_Category, COUNT(*) AS Responses, AVG(Rating * 1.0) AS AvgRating
FROM dbo.FactCustomerFeedback
GROUP BY Feedback_Category
ORDER BY AvgRating DESC;
GO

SELECT TOP 10 c.Customer_ID, c.Age_Group, COUNT(*) AS Orders, SUM(f.TotalSales) AS Revenue
FROM dbo.FactSales f
JOIN dbo.DimCustomer c ON c.CustomerKey = f.CustomerKey
GROUP BY c.Customer_ID, c.Age_Group
ORDER BY Revenue DESC;
GO

SELECT st.Store_Location, b.Bike_Model, i.ClosingStock
FROM dbo.FactInventory i
JOIN dbo.DimStore st ON st.StoreKey = i.StoreKey
JOIN dbo.DimBike b ON b.BikeKey = i.BikeKey
WHERE i.SnapshotDateKey = (SELECT MAX(SnapshotDateKey) FROM dbo.FactInventory)
ORDER BY st.Store_Location, b.Bike_Model;
GO
