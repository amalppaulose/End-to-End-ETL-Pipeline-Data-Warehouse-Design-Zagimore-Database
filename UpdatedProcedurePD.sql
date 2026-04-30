CREATE PROCEDURE Prouduct_Dimension_Refresh()
BEGIN

INSERT Into pappal_ZAGIMORE_DS.Product_Dimension(ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,Extraction_time_stamp,P_Loaded,DVF,DVU,CurrentStatus)
SELECT p.productid,p.productname,p.productprice,v.vendorid,v.vendorname,c.categoryid,c.categoryname,NULL,NULL,"Sales Product",NOW(),FALSE,NOW(),"2030-01-01",TRUE
FROM pappal_ZAGIMORE.product p,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c
Where p.vendorid=v.vendorid and p.categoryid=c.categoryid
AND p.productid NOT IN (SELECT ProductID 
FROM pappal_ZAGIMORE_DS.Product_Dimension
WHERE ProductType="Sales Product")
UNION
SELECT rp.productid,rp.productname,NULL,v.vendorid,v.vendorname,c.categoryid,c.categoryname,rp.productpricedaily,rp.productpriceweekly,"Rental Product",NOW(),FALSE,NOW(),"2030-01-01",TRUE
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
