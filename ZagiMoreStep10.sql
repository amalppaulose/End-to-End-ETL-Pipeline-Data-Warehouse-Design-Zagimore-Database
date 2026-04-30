--Creating Product Dimension Refresh
ALTER TABLE pappal_ZAGIMORE_DS.Product_Dimension
ADD Extraction_time_stamp TIMESTAMP,
ADD P_Loaded BOOLEAN;

UPDATE pappal_ZAGIMORE_DS.Product_Dimension
SET Extraction_time_stamp=NOW()-INTERVAL 14 DAY,
P_Loaded=TRUE;

--Refreshing the Product Dimension
--Exacting and Populating new Product
INSERT Into pappal_ZAGIMORE_DS.Product_Dimension(ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,Extraction_time_stamp,P_Loaded)
SELECT p.productid,p.productname,p.productprice,v.vendorid,v.vendorname,c.categoryid,c.categoryname,NULL,NULL,"Sales Product",NOW(),FALSE
FROM pappal_ZAGIMORE.product p,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where p.vendorid=v.vendorid and p.categoryid=c.categoryid
AND p.productid NOT IN (SELECT ProductID 
FROM pappal_ZAGIMORE_DS.Product_Dimension
WHERE ProductType="Sales Product")
UNION
SELECT rp.productid,rp.productname,NULL,v.vendorid,v.vendorname,c.categoryid,c.categoryname,rp.productpricedaily,rp.productpriceweekly,"Rental Product",NOW(),FALSE
FROM pappal_ZAGIMORE.rentalProducts rp,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where rp.vendorid=v.vendorid and rp.categoryid=c.categoryid
AND rp.productid NOT IN (SELECT ProductID 
FROM pappal_ZAGIMORE_DS.Product_Dimension 
Where ProductType="Rental Product");

--Inserting new product values
INSERT INTO pappal_ZAGIMORE.product(productid,productname,productprice,vendorid,categoryid) VALUES('8X3','Sports Bag',200,'PG','CP');
INSERT INTO pappal_ZAGIMORE.product(productid,productname,productprice,vendorid,categoryid) VALUES('4X9','Laptop',500,'MK','CP');
INSERT INTO pappal_ZAGIMORE.rentalProducts(productid, productname, productpricedaily, productpriceweekly, vendorid, categoryid) VALUES ('6X6','Bike',20, 60,'MK','CP');
INSERT INTO pappal_ZAGIMORE.rentalProducts(productid, productname, productpricedaily, productpriceweekly, vendorid, categoryid) VALUES ('8X8','Jumbo Tent',60, 100,'MK','CP');

--Loading the values into from Ds to DW
INSERT Into pappal_ZAGIMORE_DW.Product_Dimension(ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType)
SELECT ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType
FROM pappal_ZAGIMORE_DS.Product_Dimension
Where P_Loaded=FALSE;

UPDATE pappal_ZAGIMORE_DS.Product_Dimension
SET P_Loaded=TRUE
WHERE P_Loaded=FALSE;

--Creation procedure for Product Dimension refresh
CREATE PROCEDURE Prouduct_Dimension_Refresh()
BEGIN

INSERT Into pappal_ZAGIMORE_DS.Product_Dimension(ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,Extraction_time_stamp,P_Loaded)
SELECT p.productid,p.productname,p.productprice,v.vendorid,v.vendorname,c.categoryid,c.categoryname,NULL,NULL,"Sales Product",NOW(),FALSE
FROM pappal_ZAGIMORE.product p,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where p.vendorid=v.vendorid and p.categoryid=c.categoryid
AND p.productid NOT IN (SELECT ProductID 
FROM pappal_ZAGIMORE_DS.Product_Dimension
WHERE ProductType="Sales Product")
UNION
SELECT rp.productid,rp.productname,NULL,v.vendorid,v.vendorname,c.categoryid,c.categoryname,rp.productpricedaily,rp.productpriceweekly,"Rental Product",NOW(),FALSE
FROM pappal_ZAGIMORE.rentalProducts rp,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where rp.vendorid=v.vendorid and rp.categoryid=c.categoryid
AND rp.productid NOT IN (SELECT ProductID 
FROM pappal_ZAGIMORE_DS.Product_Dimension 
Where ProductType="Rental Product");

INSERT Into pappal_ZAGIMORE_DW.Product_Dimension(ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType)
SELECT ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType
FROM pappal_ZAGIMORE_DS.Product_Dimension
Where P_Loaded=FALSE;

UPDATE pappal_ZAGIMORE_DS.Product_Dimension
SET P_Loaded=TRUE
WHERE P_Loaded=FALSE;

END

--Inserting new product values
INSERT INTO pappal_ZAGIMORE.product(productid,productname,productprice,vendorid,categoryid) VALUES('8X4','Water Bottle',50,'PG','CP');
INSERT INTO pappal_ZAGIMORE.product(productid,productname,productprice,vendorid,categoryid) VALUES('5X9','Nike Shoes',400,'MK','CP');
INSERT INTO pappal_ZAGIMORE.rentalProducts(productid, productname, productpricedaily, productpriceweekly, vendorid, categoryid) VALUES ('6X3','mini Tent',40, 60,'MK','CP');
INSERT INTO pappal_ZAGIMORE.rentalProducts(productid, productname, productpricedaily, productpriceweekly, vendorid, categoryid) VALUES ('8X3','Snow Boots',50, 110,'MK','CP');
