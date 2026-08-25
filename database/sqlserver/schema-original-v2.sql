CREATE TABLE [Roles] (
  [Role_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Role_Name] nvarchar(255) NOT NULL
)
GO

CREATE TABLE [Currencies] (
  [Currency_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Currency_Code] nvarchar(255) NOT NULL,
  [Exchange_Rate] decimal(18,4) DEFAULT (1)
)
GO

CREATE TABLE [Manufacturers] (
  [Manufacturer_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Manufacturer_Name] nvarchar(255) NOT NULL,
  [Country] nvarchar(255)
)
GO

CREATE TABLE [Suppliers] (
  [Supplier_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Supplier_Name] nvarchar(255) NOT NULL,
  [Phone] nvarchar(255),
  [Address] nvarchar(255),
  [Return_Period_Days] int DEFAULT (30)
)
GO

CREATE TABLE [Customers] (
  [Customer_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Customer_Name] nvarchar(255) NOT NULL,
  [Phone] nvarchar(255),
  [Credit_Limit] decimal(18,2) DEFAULT (0)
)
GO

CREATE TABLE [Users] (
  [User_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Role_ID] int NOT NULL,
  [Username] nvarchar(255) UNIQUE NOT NULL,
  [Password_Hash] nvarchar(255) NOT NULL,
  [Full_Name] nvarchar(255),
  [Is_Active] bit DEFAULT (1)
)
GO

CREATE TABLE [Permissions] (
  [Permission_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Role_ID] int NOT NULL,
  [Module_Name] nvarchar(255) NOT NULL,
  [Can_View] bit DEFAULT (0),
  [Can_Edit] bit DEFAULT (0),
  [Can_Delete] bit DEFAULT (0)
)
GO

CREATE TABLE [Audit_Logs] (
  [Log_ID] int PRIMARY KEY IDENTITY(1, 1),
  [User_ID] int NOT NULL,
  [Action] nvarchar(255) NOT NULL,
  [Table_Name] nvarchar(255) NOT NULL,
  [Record_ID] int,
  [Timestamp] datetime DEFAULT (getdate())
)
GO

-- تمت إضافة عمود الباركود هنا
CREATE TABLE [Items_Master] (
  [Item_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Manufacturer_ID] int NOT NULL,
  [Scientific_Name] nvarchar(255) NOT NULL,
  [Commercial_Name] nvarchar(255),
  [Category] nvarchar(255),
  [Barcode] nvarchar(50), -- حقل جديد للباركود
  [Min_Alert_Level] int DEFAULT (10)
)
GO

-- إنشاء فهرس للباركود لتسريع البحث
CREATE INDEX [IX_Items_Master_Barcode] ON [Items_Master] ([Barcode]);
GO

-- تمت إضافة معامل التحويل هنا
CREATE TABLE [Item_Units] (
  [Unit_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Item_ID] int NOT NULL,
  [Unit_Name] nvarchar(255) NOT NULL,
  [Sale_Price] decimal(18,2) NOT NULL,
  [Conversion_Factor] int DEFAULT (1) NOT NULL -- حقل جديد لمعامل التحويل
)
GO

CREATE TABLE [Item_Batches] (
  [Batch_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Item_ID] int NOT NULL,
  [Batch_Number] nvarchar(255) NOT NULL,
  [Expiry_Date] date NOT NULL,
  [Qty_On_Hand] decimal(18,3) DEFAULT (0)
)
GO

CREATE TABLE [Cost_History] (
  [History_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Item_ID] int NOT NULL,
  [Transaction_Date] datetime NOT NULL,
  [New_Avg_Cost] decimal(18,2) NOT NULL
)
GO

CREATE TABLE [Accounts] (
  [Account_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Currency_ID] int NOT NULL,
  [Account_Name] nvarchar(255) NOT NULL,
  [Account_Type] nvarchar(255) NOT NULL,
  [Current_Balance] decimal(18,2) DEFAULT (0)
)
GO

CREATE TABLE [Financial_Ledger] (
  [Transaction_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Account_ID] int NOT NULL,
  [Ref_Document_ID] int,
  [Ref_Document_Type] nvarchar(255),
  [Transaction_Date] datetime DEFAULT (getdate()),
  [Debit] decimal(18,2) DEFAULT (0),
  [Credit] decimal(18,2) DEFAULT (0),
  [Description] nvarchar(255)
)
GO

CREATE TABLE [Work_Shifts] (
  [Shift_ID] int PRIMARY KEY IDENTITY(1, 1),
  [User_ID] int NOT NULL,
  [Start_Time] datetime DEFAULT (getdate()),
  [End_Time] datetime,
  [Status] nvarchar(255) DEFAULT 'Open',
  [Cash_Opening] decimal(18,2) DEFAULT (0),
  [Cash_Closing] decimal(18,2) DEFAULT (0)
)
GO

CREATE TABLE [Purchase_Inv_Header] (
  [Purchase_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Supplier_ID] int NOT NULL,
  [Invoice_Date] date NOT NULL,
  [Payment_Method] nvarchar(255) NOT NULL,
  [Total_Amount] decimal(18,2) NOT NULL,
  [Notes] nvarchar(255)
)
GO

CREATE TABLE [Purchase_Inv_Details] (
  [Detail_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Purchase_ID] int NOT NULL,
  [Item_ID] int NOT NULL,
  [Qty_Purchased] decimal(18,3) NOT NULL,
  [Bonus_Qty] decimal(18,3) DEFAULT (0),
  [Unit_Price_Total] decimal(18,2) NOT NULL
)
GO

CREATE TABLE [Purchase_Return_Header] (
  [Return_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Orig_Purchase_ID] int NOT NULL,
  [Supplier_ID] int NOT NULL,
  [Return_Date] date NOT NULL,
  [Total_Refund] decimal(18,2) NOT NULL
)
GO

CREATE TABLE [Purchase_Return_Details] (
  [PR_Detail_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Return_ID] int NOT NULL,
  [Item_ID] int NOT NULL,
  [Qty] decimal(18,3) NOT NULL,
  [Reason] nvarchar(255) NOT NULL
)
GO

CREATE TABLE [Sales_Inv_Header] (
  [Invoice_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Customer_ID] int,
  [Shift_ID] int NOT NULL,
  [Invoice_Date] datetime DEFAULT (getdate()),
  [Payment_Method] nvarchar(255) NOT NULL,
  [Total_Amount] decimal(18,2) NOT NULL
)
GO

CREATE TABLE [Sales_Inv_Details] (
  [Detail_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Invoice_ID] int NOT NULL,
  [Item_ID] int NOT NULL,
  [Batch_ID] int NOT NULL,
  [Qty] decimal(18,3) NOT NULL,
  [Unit_Price] decimal(18,2) NOT NULL,
  [Unit_Cost_At_Sale] decimal(18,2) NOT NULL
)
GO

CREATE TABLE [Sales_Return_Header] (
  [Return_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Orig_Invoice_ID] int NOT NULL,
  [Shift_ID] int NOT NULL,
  [Return_Date] datetime DEFAULT (getdate()),
  [Total_Refund] decimal(18,2) NOT NULL
)
GO

CREATE TABLE [Sales_Return_Details] (
  [SR_Detail_ID] int PRIMARY KEY IDENTITY(1, 1),
  [Return_ID] int NOT NULL,
  [Batch_ID] int NOT NULL,
  [Qty] decimal(18,3) NOT NULL,
  [Refund_Price] decimal(18,2) NOT NULL
)
GO

-- Extended Properties (Documentation)
EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'e.g., Admin, Pharmacist, Cashier',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Roles',
@level2type = N'Column', @level2name = 'Role_Name';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'ISO codes: YER, USD, SAR',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Currencies',
@level2type = N'Column', @level2name = 'Currency_Code';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Default return window in days',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Suppliers',
@level2type = N'Column', @level2name = 'Return_Period_Days';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'e.g., Sales, Inventory, Finance',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Permissions',
@level2type = N'Column', @level2name = 'Module_Name';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'INSERT/UPDATE/DELETE',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Audit_Logs',
@level2type = N'Column', @level2name = 'Action';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'e.g., Antibiotic, Analgesic',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Items_Master',
@level2type = N'Column', @level2name = 'Category';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Box, Strip, Bottle',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Item_Units',
@level2type = N'Column', @level2name = 'Unit_Name';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Assets/Liabilities/Revenue/Expenses',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Accounts',
@level2type = N'Column', @level2name = 'Account_Type';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Links to invoices/returns',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Financial_Ledger',
@level2type = N'Column', @level2name = 'Ref_Document_ID';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Purchase/Sales/Return',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Financial_Ledger',
@level2type = N'Column', @level2name = 'Ref_Document_Type';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Open/Closed',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Work_Shifts',
@level2type = N'Column', @level2name = 'Status';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Cash/Deferred',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Purchase_Inv_Header',
@level2type = N'Column', @level2name = 'Payment_Method';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'NULL for walk-in customers',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Sales_Inv_Header',
@level2type = N'Column', @level2name = 'Customer_ID';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Cash/Credit/Insurance',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Sales_Inv_Header',
@level2type = N'Column', @level2name = 'Payment_Method';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'Critical for expiry tracking',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Sales_Inv_Details',
@level2type = N'Column', @level2name = 'Batch_ID';
GO

EXEC sp_addextendedproperty
@name = N'Column_Description',
@value = 'For profit calculation',
@level0type = N'Schema', @level0name = 'dbo',
@level1type = N'Table',  @level1name = 'Sales_Inv_Details',
@level2type = N'Column', @level2name = 'Unit_Cost_At_Sale';
GO

-- Relationships (Foreign Keys)
ALTER TABLE [Users] ADD FOREIGN KEY ([Role_ID]) REFERENCES [Roles] ([Role_ID])
GO

ALTER TABLE [Permissions] ADD FOREIGN KEY ([Role_ID]) REFERENCES [Roles] ([Role_ID])
GO

ALTER TABLE [Audit_Logs] ADD FOREIGN KEY ([User_ID]) REFERENCES [Users] ([User_ID])
GO

ALTER TABLE [Items_Master] ADD FOREIGN KEY ([Manufacturer_ID]) REFERENCES [Manufacturers] ([Manufacturer_ID])
GO

ALTER TABLE [Item_Units] ADD FOREIGN KEY ([Item_ID]) REFERENCES [Items_Master] ([Item_ID])
GO

ALTER TABLE [Item_Batches] ADD FOREIGN KEY ([Item_ID]) REFERENCES [Items_Master] ([Item_ID])
GO

ALTER TABLE [Cost_History] ADD FOREIGN KEY ([Item_ID]) REFERENCES [Items_Master] ([Item_ID])
GO

ALTER TABLE [Accounts] ADD FOREIGN KEY ([Currency_ID]) REFERENCES [Currencies] ([Currency_ID])
GO

ALTER TABLE [Financial_Ledger] ADD FOREIGN KEY ([Account_ID]) REFERENCES [Accounts] ([Account_ID])
GO

ALTER TABLE [Work_Shifts] ADD FOREIGN KEY ([User_ID]) REFERENCES [Users] ([User_ID])
GO

ALTER TABLE [Purchase_Inv_Header] ADD FOREIGN KEY ([Supplier_ID]) REFERENCES [Suppliers] ([Supplier_ID])
GO

ALTER TABLE [Purchase_Inv_Details] ADD FOREIGN KEY ([Purchase_ID]) REFERENCES [Purchase_Inv_Header] ([Purchase_ID])
GO

ALTER TABLE [Purchase_Inv_Details] ADD FOREIGN KEY ([Item_ID]) REFERENCES [Items_Master] ([Item_ID])
GO

ALTER TABLE [Purchase_Return_Header] ADD FOREIGN KEY ([Orig_Purchase_ID]) REFERENCES [Purchase_Inv_Header] ([Purchase_ID])
GO

ALTER TABLE [Purchase_Return_Header] ADD FOREIGN KEY ([Supplier_ID]) REFERENCES [Suppliers] ([Supplier_ID])
GO

ALTER TABLE [Purchase_Return_Details] ADD FOREIGN KEY ([Return_ID]) REFERENCES [Purchase_Return_Header] ([Return_ID])
GO

ALTER TABLE [Purchase_Return_Details] ADD FOREIGN KEY ([Item_ID]) REFERENCES [Items_Master] ([Item_ID])
GO

ALTER TABLE [Sales_Inv_Header] ADD FOREIGN KEY ([Customer_ID]) REFERENCES [Customers] ([Customer_ID])
GO

ALTER TABLE [Sales_Inv_Header] ADD FOREIGN KEY ([Shift_ID]) REFERENCES [Work_Shifts] ([Shift_ID])
GO

ALTER TABLE [Sales_Inv_Details] ADD FOREIGN KEY ([Invoice_ID]) REFERENCES [Sales_Inv_Header] ([Invoice_ID])
GO

ALTER TABLE [Sales_Inv_Details] ADD FOREIGN KEY ([Item_ID]) REFERENCES [Items_Master] ([Item_ID])
GO

ALTER TABLE [Sales_Inv_Details] ADD FOREIGN KEY ([Batch_ID]) REFERENCES [Item_Batches] ([Batch_ID])
GO

ALTER TABLE [Sales_Return_Header] ADD FOREIGN KEY ([Orig_Invoice_ID]) REFERENCES [Sales_Inv_Header] ([Invoice_ID])
GO

ALTER TABLE [Sales_Return_Header] ADD FOREIGN KEY ([Shift_ID]) REFERENCES [Work_Shifts] ([Shift_ID])
GO

ALTER TABLE [Sales_Return_Details] ADD FOREIGN KEY ([Return_ID]) REFERENCES [Sales_Return_Header] ([Return_ID])
GO

ALTER TABLE [Sales_Return_Details] ADD FOREIGN KEY ([Batch_ID]) REFERENCES [Item_Batches] ([Batch_ID])
GO