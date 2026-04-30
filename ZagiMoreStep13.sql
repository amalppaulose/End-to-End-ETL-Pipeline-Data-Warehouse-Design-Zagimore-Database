--Type2 List of attributes Under Customer Dimension
--CustomerName
--CustomerZip

ALTER TABLE pappal_ZAGIMORE_DS.Customer_Dimension
ADD DVF DATE,
ADD DVU DATE,
ADD CurrentStatus BOOLEAN;

UPDATE pappal_ZAGIMORE_DS.Customer_Dimension
SET DVF = "2013-01-01",
DVU = "2030-01-01",
CurrentStatus = TRUE;

INSERT Into pappal_ZAGIMORE_DS.Customer_Dimension(CustomerID,CustomerName,CustomerZip,Extraction_time_stamp,C_Loaded,DVF,DVU,CurrentStatus)
SELECT c.customerid,c.customername,c.customerzip,NOW(),False,NOW(),"2030-01-01",TRUE
From pappal_ZAGIMORE.customer c, pappal_ZAGIMORE_DS.Customer_Dimension cd
WHERE c.customerid=cd.CustomerID AND cd.CurrentStatus=TRUE AND (c.customername<>cd.CustomerName OR c.customerzip<>cd.CustomerZip);

UPDATE `customer` SET `customername` = 'Rithvik' WHERE `customer`.`customerid` = '1-2-333';

UPDATE `customer` SET `customerzip` = '58059' WHERE `customer`.`customerid` = '0-1-222';

UPDATE `customer` SET `customername` = 'Kavin', `customerzip` = '13676' WHERE `customer`.`customerid` = '7-8-999';

SELECT cd1.CustomerKey,cd1.CustomerID,cd1.DVF,cd1.DVU,cd1.CurrentStatus,cd2.CustomerKey,cd2.CustomerID,cd2.DVF,cd2.DVU,cd2.CurrentStatus
FROM pappal_ZAGIMORE_DS.Customer_Dimension cd1,pappal_ZAGIMORE_DS.Customer_Dimension cd2
WHERE cd1.CustomerID=cd2.CustomerID AND cd1.DVF<cd2.DVF AND cd1.CurrentStatus=TRUE;


UPDATE pappal_ZAGIMORE_DS.Customer_Dimension cd1,pappal_ZAGIMORE_DS.Customer_Dimension cd2
SET cd1.DVU=DATE(NOW())-INTERVAL 1 DAY, cd1.CurrentStatus=FALSE
WHERE cd1.CustomerID=cd2.CustomerID AND cd1.DVF<cd2.DVF AND cd1.CurrentStatus=TRUE;

ALTER TABLE pappal_ZAGIMORE_DW.Revenue_Fact
DROP FOREIGN KEY Revenue_Fact_ibfk_2;

ALTER TABLE pappal_ZAGIMORE_DW.One_Way_Revenue_AGG_BY_Productcat
DROP FOREIGN KEY One_Way_Revenue_AGG_BY_Productcat_ibfk_1;

ALTER TABLE pappal_ZAGIMORE_DW.Customer_Dimension
ADD DVF DATE,
ADD DVU DATE,
ADD CurrentStatus BOOLEAN;

UPDATE pappal_ZAGIMORE_DW.Customer_Dimension
SET DVF = "2013-01-01",
DVU = "2030-01-01",
CurrentStatus = TRUE;

REPLACE INTO pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey,CustomerID,CustomerName,CustomerZip,DVF,DVU,CurrentStatus)
SELECT CustomerKey,CustomerID,CustomerName,CustomerZip,DVF,DVU,CurrentStatus
FROM pappal_ZAGIMORE_DS.Customer_Dimension;

ALTER TABLE pappal_ZAGIMORE_DW.Revenue_Fact
ADD CONSTRAINT Revenue_Fact_ibfk_2
FOREIGN KEY (CustomerKey) REFERENCES pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey);

ALTER TABLE pappal_ZAGIMORE_DW.One_Way_Revenue_AGG_BY_Productcat
ADD CONSTRAINT One_Way_Revenue_AGG_BY_Productcat_ibfk_1
FOREIGN KEY (CustomerKey) REFERENCES pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey);

UPDATE pappal_ZAGIMORE_DS.Customer_Dimension
SET C_Loaded=TRUE
WHERE C_Loaded=FALSE;


--Procedure to implement Customer Type 2 Changes
CREATE PROCEDURE Customer_type2_refresh()
BEGIN

INSERT Into pappal_ZAGIMORE_DS.Customer_Dimension(CustomerID,CustomerName,CustomerZip,Extraction_time_stamp,C_Loaded,DVF,DVU,CurrentStatus)
SELECT c.customerid,c.customername,c.customerzip,NOW(),False,NOW(),"2030-01-01",TRUE
From pappal_ZAGIMORE.customer c, pappal_ZAGIMORE_DS.Customer_Dimension cd
WHERE c.customerid=cd.CustomerID AND cd.CurrentStatus=TRUE AND (c.customername<>cd.CustomerName OR c.customerzip<>cd.CustomerZip);

UPDATE pappal_ZAGIMORE_DS.Customer_Dimension cd1,pappal_ZAGIMORE_DS.Customer_Dimension cd2
SET cd1.DVU=DATE(NOW())-INTERVAL 1 DAY, cd1.CurrentStatus=FALSE
WHERE cd1.CustomerID=cd2.CustomerID AND cd1.DVF<cd2.DVF AND cd1.CurrentStatus=TRUE;

ALTER TABLE pappal_ZAGIMORE_DW.Revenue_Fact
DROP FOREIGN KEY Revenue_Fact_ibfk_2;

ALTER TABLE pappal_ZAGIMORE_DW.One_Way_Revenue_AGG_BY_Productcat
DROP FOREIGN KEY One_Way_Revenue_AGG_BY_Productcat_ibfk_1;

REPLACE INTO pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey,CustomerID,CustomerName,CustomerZip,DVF,DVU,CurrentStatus)
SELECT CustomerKey,CustomerID,CustomerName,CustomerZip,DVF,DVU,CurrentStatus
FROM pappal_ZAGIMORE_DS.Customer_Dimension;

ALTER TABLE pappal_ZAGIMORE_DW.Revenue_Fact
ADD CONSTRAINT Revenue_Fact_ibfk_2
FOREIGN KEY (CustomerKey) REFERENCES pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey);

ALTER TABLE pappal_ZAGIMORE_DW.One_Way_Revenue_AGG_BY_Productcat
ADD CONSTRAINT One_Way_Revenue_AGG_BY_Productcat_ibfk_1
FOREIGN KEY (CustomerKey) REFERENCES pappal_ZAGIMORE_DW.Customer_Dimension(CustomerKey);

UPDATE pappal_ZAGIMORE_DS.Customer_Dimension
SET C_Loaded=TRUE
WHERE C_Loaded=FALSE;

END