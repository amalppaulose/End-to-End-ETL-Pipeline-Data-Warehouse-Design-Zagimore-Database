--Creating daily store snapshot
Create Table daily_store_snapshot as 
SELECT SUM(rf.UnitsSold) as TotalUnitsSold, SUM(rf.Dollars_Generated) as TotalDollarsGenerated,
COUNT(DISTINCT rf.Tid) as Totalnooftrx, AVG(rf.Dollars_Generated) as AVGDollarsGenerated, rf.CalendarKey,rf.StoreKey
From pappal_ZAGIMORE_DS.Revenue_Fact rf
Group by rf.CalendarKey,rf.StoreKey;

ALTER TABLE daily_store_snapshot
ADD PRIMARY KEY (CalendarKey,StoreKey)

--Adding metrics to daily store snapshot
ALTER Table daily_store_snapshot
ADD Footwear_Revenue Decimal(9,2),
ADD High_Revenue_TRX_Count INT,
ADD Local_Revenue Decimal(9,2); 

--Updating local revenue in DSS
CREATE TABLE LR as
SELECT SUM(rf.Dollars_Generated) as Local_Revenue,rf.StoreKey,rf.CalendarKey
From pappal_ZAGIMORE_DS.Revenue_Fact rf,pappal_ZAGIMORE_DS.Store_Dimension sd,pappal_ZAGIMORE_DS.Customer_Dimension cd
WHERE rf.StoreKey=sd.StoreKey and rf.CustomerKey=cd.CustomerKey and LEFT(cd.CustomerZip,2)=LEFT(sd.StoreZip,2)
Group by rf.StoreKey,rf.CalendarKey;

UPDATE daily_store_snapshot dss,LR 
SET dss.Local_Revenue=LR.Local_Revenue
WHERE dss.StoreKey=LR.StoreKey AND dss.CalendarKey=LR.CalendarKey;

UPDATE daily_store_snapshot
SET Local_Revenue=0 
WHERE Local_Revenue is NULL;

--Populating Footwear revenue in dss
CREATE TABLE FR as
SELECT SUM(rf.Dollars_Generated) as Footwear_Revenue,rf.CalendarKey,rf.StoreKey
FROM pappal_ZAGIMORE_DS.Product_Dimension pd,pappal_ZAGIMORE_DS.Revenue_Fact rf
WHERE pd.ProductKey=rf.ProductKey and pd.CategoryName="Footwear"
Group by rf.CalendarKey,rf.StoreKey;

UPDATE daily_store_snapshot dss,FR 
SET dss.Footwear_Revenue=FR.Footwear_Revenue
WHERE dss.StoreKey=FR.StoreKey AND dss.CalendarKey=FR.CalendarKey;

UPDATE daily_store_snapshot
SET Footwear_Revenue=0 
WHERE Footwear_Revenue is NULL;

--Populating Transactions count with more than $100 revenue
CREATE TABLE HR as
SELECT COUNT(DISTINCT rf.Tid) as High_Revenue_TRX_Count,rf.CalendarKey,rf.StoreKey
FROM pappal_ZAGIMORE_DS.Revenue_Fact rf
WHERE rf.Dollars_Generated>100
GROUP BY rf.CalendarKey,rf.StoreKey;

UPDATE daily_store_snapshot dss,HR 
SET dss.High_Revenue_TRX_Count=HR.High_Revenue_TRX_Count
WHERE dss.StoreKey=HR.StoreKey AND dss.CalendarKey=HR.CalendarKey;

UPDATE daily_store_snapshot
SET High_Revenue_TRX_Count=0 
WHERE High_Revenue_TRX_Count is NULL;

--Loading Daily store snapshot FROM DS to DW
CREATE TABLE pappal_ZAGIMORE_DW.daily_store_snapshot as
SELECT *
FROM pappal_ZAGIMORE_DS.daily_store_snapshot;

ALTER TABLE pappal_ZAGIMORE_DW.daily_store_snapshot
ADD PRIMARY KEY (CalendarKey,StoreKey);

Alter TABLE pappal_ZAGIMORE_DW.daily_store_snapshot
ADD FOREIGN Key(StoreKey) REFERENCES pappal_ZAGIMORE_DW.Store_Dimension(StoreKey),
ADD FOREIGN Key(CalendarKey) REFERENCES pappal_ZAGIMORE_DW.Calendar_Dimension(CalendarKey);