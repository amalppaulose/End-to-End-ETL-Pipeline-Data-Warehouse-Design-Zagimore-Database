--perform an one way aggregate by product category
--create product category dimension table
create table Product_Cat_Dimension as
Select distinct pd.CategoryID,pd.CategoryName
From pappal_ZAGIMORE_DS.Product_Dimension pd;

Alter table Product_Cat_Dimension 
ADD COLUMN Product_Cat_Key INT Auto_Increment PRIMARY KEY;

--creating oneway aggregate table
CREATE TABLE One_Way_Revenue_AGG_BY_Productcat as
Select rf.CalendarKey,rf.CustomerKey,rf.StoreKey,pcd.Product_Cat_Key,Sum(rf.UnitsSold) Total_UnitsSold,Sum(rf.Dollars_Generated) as Total_Dollars_Generated
From pappal_ZAGIMORE_DS.Revenue_Fact rf,pappal_ZAGIMORE_DS.Product_Cat_Dimension pcd,pappal_ZAGIMORE_DS.Product_Dimension pd
Where rf.ProductKey=pd.ProductKey and pd.CategoryID=pcd.CategoryID
GROUP BY rf.CalendarKey,rf.CustomerKey,rf.StoreKey,pcd.Product_Cat_Key;

Alter TABLE One_Way_Revenue_AGG_BY_Productcat
ADD PRIMARY KEY(CustomerKey,CalendarKey,StoreKey,Product_Cat_Key);

--Populating all required table for one way aggregation into DS to DW
Create TABLE pappal_ZAGIMORE_DW.Product_Cat_Dimension as
Select * FROM pappal_ZAGIMORE_DS.Product_Cat_Dimension;

Alter table pappal_ZAGIMORE_DW.Product_Cat_Dimension 
ADD PRIMARY KEY(Product_Cat_Key);

CREATE TABLE pappal_ZAGIMORE_DW.One_Way_Revenue_AGG_BY_Productcat
Select * From pappal_ZAGIMORE_DS.One_Way_Revenue_AGG_BY_Productcat;

Alter TABLE pappal_ZAGIMORE_DW.One_Way_Revenue_AGG_BY_Productcat
ADD PRIMARY KEY(CustomerKey,CalendarKey,StoreKey,Product_Cat_Key);

Alter TABLE pappal_ZAGIMORE_DW.One_Way_Revenue_AGG_BY_Productcat
ADD FOREIGN Key(CustomerKey) REFERENCES pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey),
ADD FOREIGN Key(CalendarKey) REFERENCES pappal_ZAGIMORE_DW.Calendar_Dimension(CalendarKey),
ADD FOREIGN Key(StoreKey) REFERENCES pappal_ZAGIMORE_DW.Store_Dimension(StoreKey),
ADD FOREIGN Key(Product_Cat_Key) REFERENCES pappal_ZAGIMORE_DW.Product_Cat_Dimension(Product_Cat_Key);