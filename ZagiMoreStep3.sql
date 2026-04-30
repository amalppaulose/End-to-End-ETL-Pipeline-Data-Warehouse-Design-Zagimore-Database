--Extracting Sales Revenue Fact
SELECT st.tid as TID,p.productprice*sv.noofitems as Dollars_Generated,sv.noofitems as UnitsSold,"Sales" as RevenueType,p.productid,st.customerid,st.storeid,st.tdate
FROM pappal_ZAGIMORE.salestransaction st,pappal_ZAGIMORE.soldvia sv,pappal_ZAGIMORE.product p
WHERE st.tid=sv.tid and sv.productid=p.productid;

--Extracting Daily Rental Revenue Fact
SELECT rt.tid as TID,rv.duration*rp.productpricedaily as Dollar_Generated,rv.duration as UnitsSold,"Rental,Daily" as RevenueType,rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="D";

--Extracting Weekly Rental Revenue Fact
SELECT rt.tid as TID,rv.duration*rp.productpriceweekly as Dollar_Generated,rv.duration as UnitsSold,"Rental,Weekly" as RevenueType,rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="W";

--Creation of intermediate Fact Table
DROP TABLE IF EXISTS ift;

CREATE TABLE ift AS 
SELECT st.tid as TID,p.productprice*sv.noofitems as Dollars_Generated,sv.noofitems as UnitsSold,"Sales" as RevenueType,p.productid,st.customerid,st.storeid,st.tdate
FROM pappal_ZAGIMORE.salestransaction st,pappal_ZAGIMORE.soldvia sv,pappal_ZAGIMORE.product p
WHERE st.tid=sv.tid and sv.productid=p.productid
UNION
SELECT rt.tid as TID,rv.duration*rp.productpricedaily as Dollar_Generated,rv.duration as UnitsSold,"Rental,Daily" as RevenueType,rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="D"
UNION
SELECT rt.tid as TID,rv.duration*rp.productpriceweekly as Dollar_Generated,rv.duration as UnitsSold,"Rental,Weekly" as RevenueType,rp.productid,rt.customerid,rt.storeid,rt.tdate
FROM pappal_ZAGIMORE.rentvia rv,pappal_ZAGIMORE.rentaltransaction rt,pappal_ZAGIMORE.rentalProducts rp
WHERE rv.productid=rp.productid and rt.tid=rv.tid and rv.rentaltype="W";

