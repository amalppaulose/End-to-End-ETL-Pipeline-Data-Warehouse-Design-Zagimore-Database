--Populating records into calendar dimension
CREATE PROCEDURE PopulateCalendar()
BEGIN 
DECLARE i INT DEFAULT 0;
myloop: LOOP 
INSERT INTO Calendar_Dimension(FullDate)
SELECT DATE_ADD("2013-01-01",INTERVAL i DAY);
SET i=i+1;
IF i=10000 THEN 
LEAVE myloop;
END IF;
END LOOP myloop;
UPDATE Calendar_Dimension 
SET CalendarMonth=MONTH(FullDate),
CalendarYear=YEAR(FullDate),
UPDATE Calendar_Dimension
SET MonthYear= CONCAT(CalendarMonth,CalendarYear);
END;
--END of Populating records into calendar dimension

--LOADING the records into calendar_Dimension from DS to DW
INSERT INTO pappal_ZAGIMORE_DW.Calendar_Dimension(CalendarKey, CalendarMonth, CalendarYear, FullDate, MonthYear)
SELECT CalendarKey, CalendarMonth, CalendarYear, FullDate, MonthYear
FROM pappal_ZAGIMORE_DS.Calendar_Dimension;
--end of LOADING the records into calendar_Dimension from DS to DW

-- populating the records into customer dimension from zagimore to ds
INSERT Into pappal_ZAGIMORE_DS.Customer_Dimension(CustomerID,CustomerName,CustomerZip)
SELECT c.customerid,c.customername,c.customerzip
From pappal_ZAGIMORE.customer c;
--end of populating the records into customer dimension from zagimore to ds

--LOADING the records into Customer_Dimension from DS to DW
INSERT INTO pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey,CustomerID,CustomerName,CustomerZip)
SELECT CustomerKey,CustomerID,CustomerName,CustomerZip
FROM pappal_ZAGIMORE_DS.Customer_Dimension;
--end of LOADING the records into Customer_Dimension from DS to DW

--populating The records into the Store Dimension from ZagiMore to ds
INSERT Into pappal_ZAGIMORE_DS.Store_Dimension(StoreID,StoreZip,RegionID,RegionName)
SELECT s.storeid,s.storezip,r.regionid,r.regionname
FROM pappal_ZAGIMORE.store s,pappal_ZAGIMORE.region r
Join s.regionid=r.regionid;
--end of populating The records into the Store Dimension from ZagiMore to ds

--LOADING the records into Store_Dimension from DS to DW
INSERT Into pappal_ZAGIMORE_DW.Store_Dimension(StoreKey,StoreID,StoreZip,RegionID,RegionName)
SELECT StoreKey,StoreID,StoreZip,RegionID,RegionName
FROM pappal_ZAGIMORE_DS.Store_Dimension;
--END of LOADING records into Store_Dimension from DS to DW

--populating The records into the Product Dimension from ZagiMore to ds
INSERT Into pappal_ZAGIMORE_DS.Product_Dimension(ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType)
SELECT p.productid,p.productname,p.productprice,v.vendorid,v.vendorname,c.categoryid,c.categoryname,NULL,NULL,"Sales Product"
FROM pappal_ZAGIMORE.product p,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where p.vendorid=v.vendorid and p.categoryid=c.categoryid
UNION
SELECT rp.productid,rp.productname,NULL,v.vendorid,v.vendorname,c.categoryid,c.categoryname,rp.productpricedaily,rp.productpriceweekly,"Rental Product"
FROM pappal_ZAGIMORE.rentalProducts rp,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where rp.vendorid=v.vendorid and rp.categoryid=c.categoryid
--end of populating The records into the Product Dimension from ZagiMore to ds

--LOADING the records into Product_Dimension from DS to DW
INSERT Into pappal_ZAGIMORE_DW.Product_Dimension(ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType)
SELECT ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType
FROM pappal_ZAGIMORE_DS.Product_Dimension
--LOADING the records into Product_Dimension from DS to DW

