/*
  FEDRA - SQL Server schema hardening
  Run after schema-original-v2.sql on a disposable test database first.
  This file is intentionally separate from the team's original schema.
*/

SET NOCOUNT ON;
GO

/* Prevent duplicate business identifiers. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Roles_Role_Name' AND object_id = OBJECT_ID(N'dbo.Roles'))
    CREATE UNIQUE INDEX [UX_Roles_Role_Name] ON [dbo].[Roles] ([Role_Name]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Currencies_Currency_Code' AND object_id = OBJECT_ID(N'dbo.Currencies'))
    CREATE UNIQUE INDEX [UX_Currencies_Currency_Code] ON [dbo].[Currencies] ([Currency_Code]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Items_Master_Barcode' AND object_id = OBJECT_ID(N'dbo.Items_Master'))
    CREATE UNIQUE INDEX [UX_Items_Master_Barcode] ON [dbo].[Items_Master] ([Barcode]) WHERE [Barcode] IS NOT NULL;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Item_Units_Item_Unit' AND object_id = OBJECT_ID(N'dbo.Item_Units'))
    CREATE UNIQUE INDEX [UX_Item_Units_Item_Unit] ON [dbo].[Item_Units] ([Item_ID], [Unit_Name]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Item_Batches_Item_Batch_Number' AND object_id = OBJECT_ID(N'dbo.Item_Batches'))
    CREATE UNIQUE INDEX [UX_Item_Batches_Item_Batch_Number] ON [dbo].[Item_Batches] ([Item_ID], [Batch_Number]);
GO

/* Reject invalid quantities, prices, rates, and balances. */
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Currencies_Exchange_Rate_NonNegative')
    ALTER TABLE [dbo].[Currencies] ADD CONSTRAINT [CK_Currencies_Exchange_Rate_NonNegative] CHECK ([Exchange_Rate] >= 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Suppliers_Return_Period_NonNegative')
    ALTER TABLE [dbo].[Suppliers] ADD CONSTRAINT [CK_Suppliers_Return_Period_NonNegative] CHECK ([Return_Period_Days] >= 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Items_Master_Min_Alert_Level_NonNegative')
    ALTER TABLE [dbo].[Items_Master] ADD CONSTRAINT [CK_Items_Master_Min_Alert_Level_NonNegative] CHECK ([Min_Alert_Level] >= 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Item_Units_Price_NonNegative')
    ALTER TABLE [dbo].[Item_Units] ADD CONSTRAINT [CK_Item_Units_Price_NonNegative] CHECK ([Sale_Price] >= 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Item_Units_Conversion_Factor_Positive')
    ALTER TABLE [dbo].[Item_Units] ADD CONSTRAINT [CK_Item_Units_Conversion_Factor_Positive] CHECK ([Conversion_Factor] > 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Item_Batches_Qty_NonNegative')
    ALTER TABLE [dbo].[Item_Batches] ADD CONSTRAINT [CK_Item_Batches_Qty_NonNegative] CHECK ([Qty_On_Hand] >= 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Purchase_Details_Quantities_Positive')
    ALTER TABLE [dbo].[Purchase_Inv_Details] ADD CONSTRAINT [CK_Purchase_Details_Quantities_Positive] CHECK ([Qty_Purchased] > 0 AND [Bonus_Qty] >= 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Sales_Details_Quantity_Positive')
    ALTER TABLE [dbo].[Sales_Inv_Details] ADD CONSTRAINT [CK_Sales_Details_Quantity_Positive] CHECK ([Qty] > 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Sales_Return_Details_Quantity_Positive')
    ALTER TABLE [dbo].[Sales_Return_Details] ADD CONSTRAINT [CK_Sales_Return_Details_Quantity_Positive] CHECK ([Qty] > 0);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name = N'CK_Financial_Ledger_Debit_Credit_NonNegative')
    ALTER TABLE [dbo].[Financial_Ledger] ADD CONSTRAINT [CK_Financial_Ledger_Debit_Credit_NonNegative] CHECK ([Debit] >= 0 AND [Credit] >= 0 AND NOT ([Debit] > 0 AND [Credit] > 0));
GO

/* Useful lookup indexes for FEFO and operational screens. */
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Item_Batches_FEFO' AND object_id = OBJECT_ID(N'dbo.Item_Batches'))
    CREATE INDEX [IX_Item_Batches_FEFO] ON [dbo].[Item_Batches] ([Item_ID], [Expiry_Date], [Batch_ID]) INCLUDE ([Qty_On_Hand]);
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Audit_Logs_User_Timestamp' AND object_id = OBJECT_ID(N'dbo.Audit_Logs'))
    CREATE INDEX [IX_Audit_Logs_User_Timestamp] ON [dbo].[Audit_Logs] ([User_ID], [Timestamp]);
GO

/* Known modeling gap: purchase details need Batch_ID/Expiry_Date in the implementation phase. */
