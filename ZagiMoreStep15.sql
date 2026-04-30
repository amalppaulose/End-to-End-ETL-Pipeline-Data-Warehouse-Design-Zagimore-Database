DROP PROCEDURE IF EXISTS Product_Dimension_Refresh;
DELIMITER //
CREATE PROCEDURE Product_Dimension_Refresh()
BEGIN

INSERT Into pappal_ZAGIMORE_DS.Product_Dimension(ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,Extraction_time_stamp,P_Loaded,DVF,DVU,CurrentStatus)
SELECT p.productid,p.productname,p.productprice,v.vendorid,v.vendorname,c.categoryid,c.categoryname,NULL,NULL,"Sales Product",DATE(NOW()),FALSE,DATE(NOW()),"2030-01-01",TRUE
FROM pappal_ZAGIMORE.product p,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where p.vendorid=v.vendorid and p.categoryid=c.categoryid
AND p.productid NOT IN (SELECT ProductID 
FROM pappal_ZAGIMORE_DS.Product_Dimension
WHERE ProductType="Sales Product")
UNION
SELECT rp.productid,rp.productname,NULL,v.vendorid,v.vendorname,c.categoryid,c.categoryname,rp.productpricedaily,rp.productpriceweekly,"Rental Product",DATE(NOW()),FALSE,DATE(NOW()),"2030-01-01",TRUE
FROM pappal_ZAGIMORE.rentalProducts rp,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where rp.vendorid=v.vendorid and rp.categoryid=c.categoryid
AND rp.productid NOT IN (SELECT ProductID 
FROM pappal_ZAGIMORE_DS.Product_Dimension 
Where ProductType="Rental Product");

INSERT Into pappal_ZAGIMORE_DW.Product_Dimension(ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,DVF,DVU,CurrentStatus)
SELECT ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,DVF,DVU,CurrentStatus
FROM pappal_ZAGIMORE_DS.Product_Dimension
Where P_Loaded=FALSE;

UPDATE pappal_ZAGIMORE_DS.Product_Dimension
SET P_Loaded=TRUE
WHERE P_Loaded=FALSE;
END

INSERT INTO pappal_ZAGIMORE.product(productid,productname,productprice,vendorid,categoryid) VALUES('1X0','NIKE Sports Bag',500,'PG','CP');
INSERT INTO pappal_ZAGIMORE.product(productid,productname,productprice,vendorid,categoryid) VALUES('4X0','MACBOOK',900,'MK','CP');
INSERT INTO pappal_ZAGIMORE.rentalProducts(productid, productname, productpricedaily, productpriceweekly, vendorid, categoryid) VALUES ('6X9','Car',50, 100,'MK','CP');
INSERT INTO pappal_ZAGIMORE.rentalProducts(productid, productname, productpricedaily, productpriceweekly, vendorid, categoryid) VALUES ('8X0','BAG',25, 130,'MK','CP');

DROP PROCEDURE IF EXISTS Customer_refresh;
DELIMITER //
CREATE PROCEDURE Customer_Dimension_refresh()
BEGIN
INSERT Into pappal_ZAGIMORE_DS.Customer_Dimension(CustomerID,CustomerName,CustomerZip,Extraction_time_stamp,C_Loaded,DVF,DVU,CurrentStatus)
SELECT c.customerid,c.customername,c.customerzip,DATE(NOW()),False,DATE(NOW()),"2030-01-01",TRUE
From pappal_ZAGIMORE.customer c
WHERE c.CustomerID NOT IN (SELECT CustomerID from pappal_ZAGIMORE_DS.Customer_Dimension);

INSERT INTO pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey,CustomerID,CustomerName,CustomerZip,DVF,DVU,CurrentStatus)
SELECT CustomerKey,CustomerID,CustomerName,CustomerZip,DVF,DVU,CurrentStatus
FROM pappal_ZAGIMORE_DS.Customer_Dimension
WHERE C_Loaded=False;

UPDATE pappal_ZAGIMORE_DS.Customer_Dimension
SET C_Loaded=TRUE
WHERE C_Loaded=False;
END;

INSERT INTO pappal_ZAGIMORE.customer VALUES('4-8-118','Hardik','10668');
INSERT INTO pappal_ZAGIMORE.customer VALUES('6-6-645','Krunal','10668');
