--Implementation of type ii changes on product dimension

--ADDING Columns DateValidFrom, DateValidUntil AND Current Status into Product Dimension
ALTER TABLE pappal_ZAGIMORE_DS.Product_Dimension
ADD DVF DATE,
ADD DVU DATE,
ADD CurrentStatus BOOLEAN;

UPDATE pappal_ZAGIMORE_DS.Product_Dimension
SET DVF = "2013-01-01",
DVU = "2030-01-01",
CurrentStatus = TRUE;

--Inserting the Type ii Changes into DS
INSERT Into pappal_ZAGIMORE_DS.Product_Dimension(ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,Extraction_time_stamp,P_Loaded,DVF,DVU,CurrentStatus)
SELECT p.productid,p.productname,p.productprice,v.vendorid,v.vendorname,c.categoryid,c.categoryname,NULL,NULL,"Sales Product",NOW(),FALSE,DATE(NOW()),"2030-01-01",TRUE
FROM pappal_ZAGIMORE.product p,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c,pappal_ZAGIMORE_DS.Product_Dimension pd
Where p.vendorid=v.vendorid AND p.categoryid=c.categoryid AND pd.ProductID=p.productid AND pd.ProductType="Sales Product" AND (p.productname <> pd.ProductName OR pd.ProductSalesPrice <> p.productprice OR v.vendorid <> pd.VendorID OR v.vendorname <> v.VendorName)
UNION
SELECT rp.productid,rp.productname,NULL,v.vendorid,v.vendorname,c.categoryid,c.categoryname,rp.productpricedaily,rp.productpriceweekly,"Rental Product",NOW(),FALSE,DATE(NOW()),"2030-01-01",TRUE
FROM pappal_ZAGIMORE.rentalProducts rp,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c,pappal_ZAGIMORE_DS.Product_Dimension pd
Where rp.vendorid=v.vendorid AND rp.categoryid=c.categoryid AND pd.ProductID=rp.productid AND pd.ProductType="Rental Product" AND (rp.productname <> pd.ProductName OR pd.ProductRentalPriceDaily <> rp.productpricedaily OR pd.ProductRentalPriceWeekly <> rp.productpriceweekly OR v.vendorid <> pd.VendorID OR v.vendorname <> v.VendorName);

--Changing the values in source
UPDATE `rentalProducts` 
SET `productname` = 'Leather Bag', `productpricedaily` = '20.00', `productpriceweekly` = '80.00' 
WHERE `rentalProducts`.`productid` = '1X1';

UPDATE `product` 
SET `productname` = 'Instant Camera', `productprice` = '200.00' 
WHERE `product`.`productid` = '4X3';

--Updating the Current status and DateValidUntill for Previous Record
UPDATE pappal_ZAGIMORE_DS.Product_Dimension pd1, pappal_ZAGIMORE_DS.Product_Dimension pd2
SET pd1.DVU=DATE(NOW())-INTERVAL 1 DAY, pd1.CurrentStatus=FALSE
WHERE pd1.ProductID=pd2.ProductID AND pd1.ProductType=pd2.ProductType AND pd1.DVF<pd2.DVF AND pd1.CurrentStatus = TRUE;

--Spot Check
SELECT pd1.ProductKey,pd1.DVF,pd1.DVU,pd1.CurrentStatus,pd2.ProductKey,pd2.DVF,pd2.DVU,pd2.CurrentStatus
FROM pappal_ZAGIMORE_DS.Product_Dimension pd1, pappal_ZAGIMORE_DS.Product_Dimension pd2
WHERE pd1.ProductID=pd2.ProductID AND pd1.ProductType=pd2.ProductType AND pd1.DVF<pd2.DVF ;

SELECT * 
FROM Product_Dimension
WHERE ProductKey in (23,45,25,46)

--ADDING columns in the DW
ALTER TABLE pappal_ZAGIMORE_DW.Product_Dimension
ADD DVF DATE,
ADD DVU DATE,
ADD CurrentStatus BOOLEAN;

UPDATE pappal_ZAGIMORE_DW.Product_Dimension
SET DVF = "2013-01-01",
DVU = "2030-01-01",
CurrentStatus = TRUE;

--Replacing values in DW
REPLACE INTO pappal_ZAGIMORE_DW.Product_Dimension(ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,DVF,DVU,CurrentStatus)
SELECT ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,DVF,DVU,CurrentStatus
FROM pappal_ZAGIMORE_DS.Product_Dimension;

--UPDATING P_loaded in DS
UPDATE pappal_ZAGIMORE_DS.Product_Dimension
SET P_Loaded=TRUE
WHERE P_Loaded=FALSE;
