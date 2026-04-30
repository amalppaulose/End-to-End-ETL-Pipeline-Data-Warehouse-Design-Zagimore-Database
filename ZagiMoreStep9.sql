--Customer dimension refresh
ALTER TABLE pappal_ZAGIMORE_DS.Customer_Dimension
ADD Extraction_time_stamp TIMESTAMP,
ADD C_Loaded BOOLEAN;

UPDATE pappal_ZAGIMORE_DS.Customer_Dimension
SET Extraction_time_stamp = NOW() - INTERVAL 12 DAY, C_Loaded=TRUE;

--Inserting new customer values
INSERT INTO pappal_ZAGIMORE.customer VALUES('4-8-111','Surya','10607');
INSERT INTO pappal_ZAGIMORE.customer VALUES('6-6-565','Sumanth','10607');

--Refreshing the Customer Dimension
--Exacting and Populating new customers
INSERT Into pappal_ZAGIMORE_DS.Customer_Dimension(CustomerID,CustomerName,CustomerZip,Extraction_time_stamp,C_Loaded)
SELECT c.customerid,c.customername,c.customerzip,NOW(),False
From pappal_ZAGIMORE.customer c
WHERE c.CustomerID NOT IN (SELECT CustomerID from pappal_ZAGIMORE_DS.Customer_Dimension);

--Loading the new customers into DW FROM DS
INSERT INTO pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey,CustomerID,CustomerName,CustomerZip)
SELECT CustomerKey,CustomerID,CustomerName,CustomerZip
FROM pappal_ZAGIMORE_DS.Customer_Dimension
WHERE C_Loaded=False;

--Updating the C loaded
UPDATE pappal_ZAGIMORE_DS.Customer_Dimension
SET C_Loaded=TRUE
WHERE C_Loaded=False;

--NEW customer values
INSERT INTO pappal_ZAGIMORE.customer VALUES('4-8-121','Virat','10668');
INSERT INTO pappal_ZAGIMORE.customer VALUES('6-6-686','Rohit','10668');

--Creating procedure for refreshing customer dimension
CREATE PROCEDURE Customer_refresh()
BEGIN
INSERT Into pappal_ZAGIMORE_DS.Customer_Dimension(CustomerID,CustomerName,CustomerZip,Extraction_time_stamp,C_Loaded)
SELECT c.customerid,c.customername,c.customerzip,NOW(),False
From pappal_ZAGIMORE.customer c
WHERE c.CustomerID NOT IN (SELECT CustomerID from pappal_ZAGIMORE_DS.Customer_Dimension);

INSERT INTO pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey,CustomerID,CustomerName,CustomerZip)
SELECT CustomerKey,CustomerID,CustomerName,CustomerZip
FROM pappal_ZAGIMORE_DS.Customer_Dimension
WHERE C_Loaded=False;

UPDATE pappal_ZAGIMORE_DS.Customer_Dimension
SET C_Loaded=TRUE
WHERE C_Loaded=False;
END;

--Store dimension Refresh
ALTER TABLE pappal_ZAGIMORE_DS.Store_Dimension
ADD Extraction_time_stamp TIMESTAMP,
ADD S_Loaded BOOLEAN;

UPDATE pappal_ZAGIMORE_DS.Store_Dimension
SET Extraction_time_stamp = NOW() - INTERVAL 12 DAY, S_Loaded=TRUE;

--ADD New Stores 
INSERT INTO pappal_ZAGIMORE.store VALUES('S15','10608','N');
INSERT INTO pappal_ZAGIMORE.store VALUES('S16','10608','C');

--Refreshing the Store Dimension
--Exacting and Populating new Store
INSERT Into pappal_ZAGIMORE_DS.Store_Dimension(StoreID,StoreZip,RegionID,RegionName,Extraction_time_stamp,S_Loaded)
SELECT s.storeid,s.storezip,r.regionid,r.regionname,NOW(),False
FROM pappal_ZAGIMORE.store s,pappal_ZAGIMORE.region r
WHERE s.regionid=r.regionid 
and s.storeid NOT IN (SELECT StoreID FROM pappal_ZAGIMORE_DS.Store_Dimension) 

--Loading the new Store into DW FROM DS
INSERT INTO pappal_ZAGIMORE_DW.Store_Dimension(StoreKey,StoreID,StoreZip,RegionID,RegionName)
SELECT StoreKey,StoreID,StoreZip,RegionID,RegionName
FROM pappal_ZAGIMORE_DS.Store_Dimension
WHERE S_Loaded=False;

--Updating the S loaded
UPDATE pappal_ZAGIMORE_DS.Store_Dimension
SET S_Loaded=TRUE
WHERE S_Loaded=False;

--Creating procedure for refreshing Store dimension
CREATE PROCEDURE Store_Dimension_Refresh()
BEGIN
INSERT Into pappal_ZAGIMORE_DS.Store_Dimension(StoreID,StoreZip,RegionID,RegionName,Extraction_time_stamp,S_Loaded)
SELECT s.storeid,s.storezip,r.regionid,r.regionname,NOW(),False
FROM pappal_ZAGIMORE.store s,pappal_ZAGIMORE.region r
WHERE s.regionid=r.regionid 
and s.storeid NOT IN (SELECT StoreID FROM pappal_ZAGIMORE_DS.Store_Dimension);

INSERT INTO pappal_ZAGIMORE_DW.Store_Dimension(StoreKey,StoreID,StoreZip,RegionID,RegionName)
SELECT StoreKey,StoreID,StoreZip,RegionID,RegionName
FROM pappal_ZAGIMORE_DS.Store_Dimension
WHERE S_Loaded=False;

UPDATE pappal_ZAGIMORE_DS.Store_Dimension
SET S_Loaded=TRUE
WHERE S_Loaded=False;
END;

--ADD New Stores 
INSERT INTO pappal_ZAGIMORE.store VALUES('S17','10688','N');
INSERT INTO pappal_ZAGIMORE.store VALUES('S18','10688','I');

