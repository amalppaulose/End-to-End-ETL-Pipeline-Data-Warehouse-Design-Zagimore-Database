--Updating the values
UPDATE `product` 
SET `productname` = 'Sharp Knife', `productprice` = '40.00' 
WHERE `product`.`productid` = '3X2';

UPDATE `rentalProducts` 
SET `productname` = 'Truck', `productpricedaily` = '30.00', `productpriceweekly` = '100.00'
WHERE `rentalProducts`.`productid` = '6X6';

--Procedure for the Product Dimension Type2 Refresh
CREATE PROCEDURE Product_Dimension_Type2_Refresh()
BEGIN
INSERT Into pappal_ZAGIMORE_DS.Product_Dimension(ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,Extraction_time_stamp,P_Loaded,DVF,DVU,CurrentStatus)
SELECT p.productid,p.productname,p.productprice,v.vendorid,v.vendorname,c.categoryid,c.categoryname,NULL,NULL,"Sales Product",NOW(),FALSE,DATE(NOW()),"2030-01-01",TRUE
FROM pappal_ZAGIMORE.product p,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c,pappal_ZAGIMORE_DS.Product_Dimension pd
Where p.vendorid=v.vendorid AND p.categoryid=c.categoryid AND pd.ProductID=p.productid AND pd.ProductType="Sales Product" AND (p.productname <> pd.ProductName OR pd.ProductSalesPrice <> p.productprice OR v.vendorid <> pd.VendorID OR v.vendorname <> v.VendorName)
UNION
SELECT rp.productid,rp.productname,NULL,v.vendorid,v.vendorname,c.categoryid,c.categoryname,rp.productpricedaily,rp.productpriceweekly,"Rental Product",NOW(),FALSE,DATE(NOW()),"2030-01-01",TRUE
FROM pappal_ZAGIMORE.rentalProducts rp,pappal_ZAGIMORE.vendor v,pappal_ZAGIMORE.category c,pappal_ZAGIMORE_DS.Product_Dimension pd
Where rp.vendorid=v.vendorid AND rp.categoryid=c.categoryid AND pd.ProductID=rp.productid AND pd.ProductType="Rental Product" AND (rp.productname <> pd.ProductName OR pd.ProductRentalPriceDaily <> rp.productpricedaily OR pd.ProductRentalPriceWeekly <> rp.productpriceweekly OR v.vendorid <> pd.VendorID OR v.vendorname <> v.VendorName);

UPDATE pappal_ZAGIMORE_DS.Product_Dimension pd1, pappal_ZAGIMORE_DS.Product_Dimension pd2
SET pd1.DVU=DATE(NOW())-INTERVAL 1 DAY, pd1.CurrentStatus=FALSE
WHERE pd1.ProductID=pd2.ProductID AND pd1.ProductType=pd2.ProductType AND pd1.DVF<pd2.DVF AND pd1.CurrentStatus = TRUE;

ALTER TABLE pappal_ZAGIMORE_DW.Revenue_Fact
DROP FOREIGN KEY Revenue_Fact_ibfk_5;

REPLACE INTO pappal_ZAGIMORE_DW.Product_Dimension(ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,DVF,DVU,CurrentStatus)
SELECT ProductKey,ProductID,ProductName,ProductSalesPrice,VendorID,VendorName,CategoryID,CategoryName,ProductRentalPriceDaily,ProductRentalPriceWeekly,ProductType,DVF,DVU,CurrentStatus
FROM pappal_ZAGIMORE_DS.Product_Dimension;

ALTER TABLE pappal_ZAGIMORE_DW.Revenue_Fact
ADD CONSTRAINT Revenue_Fact_ibfk_5
FOREIGN KEY (ProductKey) REFERENCES pappal_ZAGIMORE_DW.Product_Dimension(ProductKey);

UPDATE pappal_ZAGIMORE_DS.Product_Dimension
SET P_Loaded=TRUE
WHERE P_Loaded=FALSE;
END

