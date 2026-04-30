-- Creation of ZagiMore_DW code
CREATE TABLE Calendar_Dimension
(
  FullDate DATE NOT NULL,
  CalendarKey INT NOT NULL,
  CalendarMonth INT(10) NOT NULL,
  CalendarYear INT NOT NULL,
  MonthYear INT NOT NULL,
  PRIMARY KEY (CalendarKey)
);

CREATE TABLE Customer_Dimension
(
  CustomerKey INT NOT NULL,
  CustomerID CHAR(7) NOT NULL,
  CustomerName VARCHAR(15) NOT NULL,
  CustomerZip CHAR(5) NOT NULL,
  PRIMARY KEY (CustomerKey)
);

CREATE TABLE Product_Dimension
(
  ProductKey INT NOT NULL,
  ProductID CHAR(3) NOT NULL,
  ProductName VARCHAR(25) NOT NULL,
  ProductSalesPrice NUMERIC(7,2) NOT NULL,
  VendorID CHAR(2) NOT NULL,
  VendorName VARCHAR(25) NOT NULL,
  CategoryID CHAR(2) NOT NULL,
  CategoryName VARCHAR(25) NOT NULL,
  ProductRentalPriceDaily NUMERIC(7,2) NOT NULL,
  ProductRentalPriceWeekly NUMERIC(7,2) NOT NULL,
  ProductType VARCHAR(20) NOT NULL,
  PRIMARY KEY (ProductKey)
);

CREATE TABLE Store_Dimension
(
  StoreKey INT NOT NULL,
  StoreID VARCHAR(3) NOT NULL,
  StoreZip CHAR(5) NOT NULL,
  RegionID CHAR(1) NOT NULL,
  RegionName VARCHAR(25) NOT NULL,
  PRIMARY KEY (StoreKey)
);

CREATE TABLE Revenue_Fact
(
  TID VARCHAR(8) NOT NULL,
  RevenueType VARCHAR(20) NOT NULL,
  UnitsSold INT NOT NULL,
  Dollars_Generated NUMERIC(7,2) NOT NULL,
  CalendarKey INT NOT NULL,
  CustomerKey INT NOT NULL,
  ProductKey INT NOT NULL,
  StoreKey INT NOT NULL,
  PRIMARY KEY (TID, RevenueType, CalendarKey, CustomerKey, ProductKey, StoreKey),
  FOREIGN KEY (CalendarKey) REFERENCES Calendar_Dimension(CalendarKey),
  FOREIGN KEY (CustomerKey) REFERENCES Customer_Dimension(CustomerKey),
  FOREIGN KEY (ProductKey) REFERENCES Product_Dimension(ProductKey),
  FOREIGN KEY (StoreKey) REFERENCES Store_Dimension(StoreKey)
);
-- End of Creation of ZagiMore_DW code

-- Creation of ZagiMore_DS code
CREATE TABLE Calendar_Dimension
(
  FullDate DATE NOT NULL,
  CalendarKey INT NOT NULL,
  CalendarMonth INT(10) NOT NULL,
  CalendarYear INT NOT NULL,
  MonthYear INT NOT NULL,
  PRIMARY KEY (CalendarKey)
);

CREATE TABLE Customer_Dimension
(
  CustomerKey INT NOT NULL,
  CustomerID CHAR(7) NOT NULL,
  CustomerName VARCHAR(15) NOT NULL,
  CustomerZip CHAR(5) NOT NULL,
  PRIMARY KEY (CustomerKey)
);

CREATE TABLE Product_Dimension
(
  ProductKey INT NOT NULL,
  ProductID CHAR(3) NOT NULL,
  ProductName VARCHAR(25) NOT NULL,
  ProductSalesPrice NUMERIC(7,2) NOT NULL,
  VendorID CHAR(2) NOT NULL,
  VendorName VARCHAR(25) NOT NULL,
  CategoryID CHAR(2) NOT NULL,
  CategoryName VARCHAR(25) NOT NULL,
  ProductRentalPriceDaily NUMERIC(7,2) NOT NULL,
  ProductRentalPriceWeekly NUMERIC(7,2) NOT NULL,
  ProductType VARCHAR(20) NOT NULL,
  PRIMARY KEY (ProductKey)
);

CREATE TABLE Store_Dimension
(
  StoreKey INT NOT NULL,
  StoreID VARCHAR(3) NOT NULL,
  StoreZip CHAR(5) NOT NULL,
  RegionID CHAR(1) NOT NULL,
  RegionName VARCHAR(25) NOT NULL,
  PRIMARY KEY (StoreKey)
);

CREATE TABLE Revenue_Fact
(
  TID VARCHAR(8) NOT NULL,
  RevenueType VARCHAR(20) NOT NULL,
  UnitsSold INT NOT NULL,
  Dollars_Generated NUMERIC(7,2) NOT NULL,
  CalendarKey INT NOT NULL,
  CustomerKey INT NOT NULL,
  ProductKey INT NOT NULL,
  StoreKey INT NOT NULL,
  PRIMARY KEY (TID, RevenueType, CalendarKey, CustomerKey, ProductKey, StoreKey)
);
-- End of Creation of ZagiMore_DS code


