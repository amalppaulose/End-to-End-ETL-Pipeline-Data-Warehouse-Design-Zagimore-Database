ALTER TABLE `ift` CHANGE `RevenueType` `RevenueType` VARCHAR(13) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL;

--populating the records into Revenue Fact Table
Insert into pappal_ZAGIMORE_DS.Revenue_Fact(TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey)
SELECT i.TID,i.RevenueType,i.UnitsSold,i.Dollars_Generated,cad.CalendarKey,cud.CustomerKey,pd.ProductKey,sd.StoreKey	
FROM pappal_ZAGIMORE_DS.Calendar_Dimension cad,pappal_ZAGIMORE_DS.Customer_Dimension cud,pappal_ZAGIMORE_DS.ift i,pappal_ZAGIMORE_DS.Product_Dimension pd,pappal_ZAGIMORE_DS.Store_Dimension sd 
WHERE i.tdate=cad.FullDate and i.storeid=sd.StoreID and i.customerid=cud.CustomerID and pd.ProductID=i.productid and left(i.RevenueType,1)=left(pd.ProductType,1);

--loading the records into RevenueFact table From DS to DW
Insert into pappal_ZAGIMORE_DW.Revenue_Fact(TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey)
SELECT TID,RevenueType,UnitsSold,Dollars_Generated,CalendarKey,CustomerKey,ProductKey,StoreKey
FROM pappal_ZAGIMORE_DS.Revenue_Fact