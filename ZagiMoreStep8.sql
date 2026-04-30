--Creating procedure for daily refresh etl activity
CREATE PROCEDURE Daily_Etl_Refresh()
BEGIN
DROP TABLE IF EXISTS ift;

CREATE TABLE ift as 
SELECT st.tid as TID,p.productprice*sv.noofitems as Dollars_Generated,sv.noofitems as UnitsSold,"Sales" as RevenueType,
p.productid,st.customerid,st.storeid,st.tdate
FROM pappal_ZAGIMORE.salestransaction st,pappal_ZAGIMORE.soldvia sv,pappal_ZAGIMORE.product p
WHERE st.tid=sv.tid AND p.productid=sv.productid 
AND st.tdate > (SELECT MAX(DATE(extraction_time_stamp)) from pappal_ZAGIMORE_DS.Revenue_Fact)
UNION
SELECT rt.tid as TID,rv.duration*rp.productpricedaily as Dollar_Generated,rv.duration as UnitsSold,"Rental,Daily" as RevenueType,
rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="D" 
AND rt.tdate > (SELECT MAX(DATE(extraction_time_stamp)) from pappal_ZAGIMORE_DS.Revenue_Fact)
UNION
SELECT rt.tid as TID,rv.duration*rp.productpriceweekly as Dollar_Generated,rv.duration as UnitsSold,"Rental,Weekly" as RevenueType,
rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="W" 
AND rt.tdate > (SELECT MAX(DATE(extraction_time_stamp)) from pappal_ZAGIMORE_DS.Revenue_Fact);

ALTER TABLE `ift` CHANGE `RevenueType` `RevenueType` VARCHAR(13) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL;

Insert into pappal_ZAGIMORE_DS.Revenue_Fact(TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey,extraction_time_stamp,F_LOADED)
SELECT i.TID,i.RevenueType,i.UnitsSold,i.Dollars_Generated,cad.CalendarKey,cud.CustomerKey,pd.ProductKey,sd.StoreKey,NOW(),False
FROM pappal_ZAGIMORE_DS.Calendar_Dimension cad,pappal_ZAGIMORE_DS.Customer_Dimension cud,pappal_ZAGIMORE_DS.ift i,
pappal_ZAGIMORE_DS.Product_Dimension pd,pappal_ZAGIMORE_DS.Store_Dimension sd 
WHERE i.tdate=cad.FullDate and i.storeid=sd.StoreID and i.customerid=cud.CustomerID 
and pd.ProductID=i.productid and left(i.RevenueType,1)=left(pd.ProductType,1);

Insert into pappal_ZAGIMORE_DW.Revenue_Fact(TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey)
SELECT TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey
FROM pappal_ZAGIMORE_DS.Revenue_Fact
where F_LOADED=False;

UPDATE pappal_ZAGIMORE_DS.Revenue_Fact
SET F_LOADED=TRUE
where F_LOADED=False;
END

-- Adding New Sales Transactions
INSERT INTO pappal_ZAGIMORE.salestransaction VALUES ('T150','9-0-111','S2','2026-03-26');
INSERT INTO pappal_ZAGIMORE.soldvia VALUES('4X2','T150',1);
INSERT INTO pappal_ZAGIMORE.soldvia VALUES('2X2','T150',1);

--Adding new rental transactions
INSERT INTO pappal_ZAGIMORE.rentaltransaction(tid, customerid, storeid, tdate) VALUES('190','0-1-222','S3','2026-03-26');
INSERT INTO pappal_ZAGIMORE.rentvia(productid, tid, rentaltype, duration) VALUES ('2X2','190','D',2);
INSERT INTO pappal_ZAGIMORE.rentvia(productid, tid, rentaltype, duration) VALUES ('1X1','190','W',2);

--Creating procedure for late arrival fact refresh 
CREATE PROCEDURE Late_arrival_Fact_refresh()
BEGIN
DROP TABLE IF EXISTS ift;

CREATE TABLE ift as 
SELECT st.tid as TID,p.productprice*sv.noofitems as Dollars_Generated,sv.noofitems as UnitsSold,"Sales" as RevenueType,
p.productid,st.customerid,st.storeid,st.tdate
FROM pappal_ZAGIMORE.salestransaction st,pappal_ZAGIMORE.soldvia sv,pappal_ZAGIMORE.product p
WHERE st.tid=sv.tid AND p.productid=sv.productid 
AND st.tid NOT IN (SELECT tid FROM pappal_ZAGIMORE_DS.Revenue_Fact)
UNION
SELECT rt.tid as TID,rv.duration*rp.productpricedaily as Dollar_Generated,rv.duration as UnitsSold,"Rental,Daily" as RevenueType,
rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="D" 
AND rt.tid NOT IN (SELECT tid FROM pappal_ZAGIMORE_DS.Revenue_Fact)
UNION
SELECT rt.tid as TID,rv.duration*rp.productpriceweekly as Dollar_Generated,rv.duration as UnitsSold,"Rental,Weekly" as RevenueType,
rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="W" 
AND rt.tid NOT IN (SELECT tid FROM pappal_ZAGIMORE_DS.Revenue_Fact);

ALTER TABLE `ift` CHANGE `RevenueType` `RevenueType` VARCHAR(13) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL;

Insert into pappal_ZAGIMORE_DS.Revenue_Fact(TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey,extraction_time_stamp,F_LOADED)
SELECT i.TID,i.RevenueType,i.UnitsSold,i.Dollars_Generated,cad.CalendarKey,cud.CustomerKey,pd.ProductKey,sd.StoreKey,NOW(),False
FROM pappal_ZAGIMORE_DS.Calendar_Dimension cad,pappal_ZAGIMORE_DS.Customer_Dimension cud,pappal_ZAGIMORE_DS.ift i,
pappal_ZAGIMORE_DS.Product_Dimension pd,pappal_ZAGIMORE_DS.Store_Dimension sd 
WHERE i.tdate=cad.FullDate and i.storeid=sd.StoreID and i.customerid=cud.CustomerID 
and pd.ProductID=i.productid and left(i.RevenueType,1)=left(pd.ProductType,1);

Insert into pappal_ZAGIMORE_DW.Revenue_Fact(TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey)
SELECT TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey
FROM pappal_ZAGIMORE_DS.Revenue_Fact
where F_LOADED=False;

UPDATE pappal_ZAGIMORE_DS.Revenue_Fact
SET F_LOADED=TRUE
where F_LOADED=False;
END

-- Adding New Sales Transactions
INSERT INTO pappal_ZAGIMORE.salestransaction VALUES ('T151','9-0-111','S2','2026-03-20');
INSERT INTO pappal_ZAGIMORE.soldvia VALUES('4X2','T151',1);
INSERT INTO pappal_ZAGIMORE.soldvia VALUES('2X2','T151',1);

--Adding new rental transactions
INSERT INTO pappal_ZAGIMORE.rentaltransaction(tid, customerid, storeid, tdate) VALUES('191','0-1-222','S3','2026-03-20');
INSERT INTO pappal_ZAGIMORE.rentvia(productid, tid, rentaltype, duration) VALUES ('2X2','191','D',2);
INSERT INTO pappal_ZAGIMORE.rentvia(productid, tid, rentaltype, duration) VALUES ('1X1','191','W',2);
