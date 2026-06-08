-- ============================================================================
-- ElectricStore-Project Database Schema (SQL Server / MS SQL)
-- Recreated from Entity Framework Core Models
-- ============================================================================

-- Create database if needed (optional)
-- CREATE DATABASE [ElectronicStore];
-- GO
-- USE [ElectronicStore];
-- GO

-- Drop tables in reverse order of dependencies to avoid constraint violations if re-running
IF OBJECT_ID('dbo.Stock_Log', 'U') IS NOT NULL DROP TABLE dbo.Stock_Log;
IF OBJECT_ID('dbo.Export_Receipt_Detail', 'U') IS NOT NULL DROP TABLE dbo.Export_Receipt_Detail;
IF OBJECT_ID('dbo.Export_Receipt', 'U') IS NOT NULL DROP TABLE dbo.Export_Receipt;
IF OBJECT_ID('dbo.Order_Detail', 'U') IS NOT NULL DROP TABLE dbo.Order_Detail;
IF OBJECT_ID('dbo.Import_Receipt_Detail', 'U') IS NOT NULL DROP TABLE dbo.Import_Receipt_Detail;
IF OBJECT_ID('dbo.Cart_Item', 'U') IS NOT NULL DROP TABLE dbo.Cart_Item;
IF OBJECT_ID('dbo.Order', 'U') IS NOT NULL DROP TABLE dbo.Order;
IF OBJECT_ID('dbo.Import_Receipt', 'U') IS NOT NULL DROP TABLE dbo.Import_Receipt;
IF OBJECT_ID('dbo.Product_Specification_Mapping', 'U') IS NOT NULL DROP TABLE dbo.Product_Specification_Mapping;
IF OBJECT_ID('dbo.Product_Image', 'U') IS NOT NULL DROP TABLE dbo.Product_Image;
IF OBJECT_ID('dbo.Comment', 'U') IS NOT NULL DROP TABLE dbo.Comment;
IF OBJECT_ID('dbo.User_Promotion', 'U') IS NOT NULL DROP TABLE dbo.User_Promotion;
IF OBJECT_ID('dbo.Cart', 'U') IS NOT NULL DROP TABLE dbo.Cart;
IF OBJECT_ID('dbo.Address', 'U') IS NOT NULL DROP TABLE dbo.Address;
IF OBJECT_ID('dbo.Product', 'U') IS NOT NULL DROP TABLE dbo.Product;
IF OBJECT_ID('dbo.Promotion', 'U') IS NOT NULL DROP TABLE dbo.Promotion;
IF OBJECT_ID('dbo.Specification_Attribute', 'U') IS NOT NULL DROP TABLE dbo.Specification_Attribute;
IF OBJECT_ID('dbo.User', 'U') IS NOT NULL DROP TABLE dbo.User;
IF OBJECT_ID('dbo.Supplier', 'U') IS NOT NULL DROP TABLE dbo.Supplier;
IF OBJECT_ID('dbo.Role', 'U') IS NOT NULL DROP TABLE dbo.Role;
IF OBJECT_ID('dbo.Promotion_Apply', 'U') IS NOT NULL DROP TABLE dbo.Promotion_Apply;
IF OBJECT_ID('dbo.Payment_Status', 'U') IS NOT NULL DROP TABLE dbo.Payment_Status;
IF OBJECT_ID('dbo.Payment', 'U') IS NOT NULL DROP TABLE dbo.Payment;
IF OBJECT_ID('dbo.Order_Status', 'U') IS NOT NULL DROP TABLE dbo.Order_Status;
IF OBJECT_ID('dbo.Country', 'U') IS NOT NULL DROP TABLE dbo.Country;
IF OBJECT_ID('dbo.Category', 'U') IS NOT NULL DROP TABLE dbo.Category;
IF OBJECT_ID('dbo.Brand', 'U') IS NOT NULL DROP TABLE dbo.Brand;
GO

-- ==========================================
-- LEVEL 0: No dependencies
-- ==========================================

-- 1. Brand Table
CREATE TABLE [Brand] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Brand_Name] NVARCHAR(50) NULL,
    CONSTRAINT [PK__Brand__3214EC07E5474E41] PRIMARY KEY ([Id])
);
GO

-- 2. Category Table
CREATE TABLE [Category] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Name] NVARCHAR(255) NULL,
    CONSTRAINT [PK__Category__3214EC07ADE177E7] PRIMARY KEY ([Id])
);
GO

-- 3. Country Table
CREATE TABLE [Country] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Country] NVARCHAR(100) NULL,
    CONSTRAINT [PK__Country__3214EC078D5E4160] PRIMARY KEY ([Id])
);
GO

-- 4. Order_Status Table
CREATE TABLE [Order_Status] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Type] NVARCHAR(20) NULL,
    CONSTRAINT [PK__Order_St__3214EC07C32CC96C] PRIMARY KEY ([Id])
);
GO

-- 5. Payment Table
CREATE TABLE [Payment] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Type] NVARCHAR(50) NULL,
    CONSTRAINT [PK__Payment__3214EC073A5CFCD4] PRIMARY KEY ([Id])
);
GO

-- 6. Payment_Status Table
CREATE TABLE [Payment_Status] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Type] NVARCHAR(50) NULL,
    CONSTRAINT [PK__Payment___3214EC0789A255EC] PRIMARY KEY ([Id])
);
GO

-- 7. Promotion_Apply Table
CREATE TABLE [Promotion_Apply] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Category_Type] INT NULL,
    CONSTRAINT [PK__Promotio__3214EC076E6B128B] PRIMARY KEY ([Id])
);
GO

-- 8. Role Table
CREATE TABLE [Role] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [type] NVARCHAR(20) NULL,
    CONSTRAINT [PK__Role__3214EC0774AFF6D5] PRIMARY KEY ([Id])
);
GO

-- 9. Supplier Table
CREATE TABLE [Supplier] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Name] NVARCHAR(100) NULL,
    [Address] NVARCHAR(255) NULL,
    [Phone] NVARCHAR(50) NULL,
    [Email] NVARCHAR(255) NULL,
    CONSTRAINT [PK__Supplier__3214EC072A744A6E] PRIMARY KEY ([Id])
);
GO


-- ==========================================
-- LEVEL 1: Dependencies on Level 0
-- ==========================================

-- 10. User Table
CREATE TABLE [User] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Role_Id] INT NULL,
    [Full_Name] NVARCHAR(50) NULL,
    [Email] NVARCHAR(100) NULL,
    [Password_Hash] NVARCHAR(100) NULL,
    [Phone] NVARCHAR(50) NULL,
    [Create_At] DATETIME NULL,
    [Is_Active] BIT NULL,
    CONSTRAINT [PK__User__3214EC0782C8B709] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_User_Role] FOREIGN KEY ([Role_Id]) REFERENCES [Role]([Id]),
    CONSTRAINT [UQ__User__A9D105342191D47F] UNIQUE ([Email])
);
GO

-- 11. Specification_Attribute Table
CREATE TABLE [Specification_Attribute] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Category_Id] INT NULL,
    [Name] NVARCHAR(100) NULL,
    CONSTRAINT [PK__Specific__3214EC0781D0AAA0] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_SACategoryId_CategoryId] FOREIGN KEY ([Category_Id]) REFERENCES [Category]([Id])
);
GO

-- 12. Promotion Table
CREATE TABLE [Promotion] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Code] NVARCHAR(50) NULL,
    [Promotion_Apply_Id] INT NULL,
    [Discount_value] DECIMAL(5,2) NULL,
    [Min_order_value] DECIMAL(18,2) NULL,
    [Max_Discount_Amount] DECIMAL(18,2) NULL,
    [Start_Date] DATETIME NULL,
    [End_Date] DATETIME NULL,
    [Usage_Limit] INT NULL,
    [Used_Count] INT NULL,
    [Is_Active] BIT NULL,
    CONSTRAINT [PK__Promotio__3214EC07C7EC2B5C] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Promotion_PromotionApply] FOREIGN KEY ([Promotion_Apply_Id]) REFERENCES [Promotion_Apply]([Id]),
    CONSTRAINT [UQ__Promotio__A25C5AA788CE7CB7] UNIQUE ([Code])
);
GO

-- 13. Product Table
CREATE TABLE [Product] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Category_Id] INT NULL,
    [Brand_Id] INT NULL,
    [Name] NVARCHAR(255) NULL,
    [Sale_Price] DECIMAL(18,2) NULL,
    [Import_Price] DECIMAL(18,2) NULL,
    [Made_In] INT NULL,
    [Stock_Quantity] INT NULL,
    [Rating] DECIMAL(2,1) NULL,
    [Description] NVARCHAR(MAX) NULL,
    [Is_Active] BIT NULL,
    [Supplier_Id] INT NULL,
    [OriginalPrice] DECIMAL(18,2) NULL,
    [SaleCount] INT NULL,
    [InstallmentTag] NVARCHAR(255) NULL,
    [Gift] NVARCHAR(255) NULL,
    CONSTRAINT [PK__Product__3214EC07B5441BCA] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Product_Brand] FOREIGN KEY ([Brand_Id]) REFERENCES [Brand]([Id]),
    CONSTRAINT [FK_Product_Category] FOREIGN KEY ([Category_Id]) REFERENCES [Category]([Id]),
    CONSTRAINT [FK_Product_Country] FOREIGN KEY ([Made_In]) REFERENCES [Country]([Id]),
    CONSTRAINT [FK_Supplier_Id] FOREIGN KEY ([Supplier_Id]) REFERENCES [Supplier]([Id])
);
GO


-- ==========================================
-- LEVEL 2: Dependencies on Level 1 & 0
-- ==========================================

-- 14. Address Table
CREATE TABLE [Address] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [User_Id] INT NULL,
    [Full_Address] NVARCHAR(MAX) NULL,
    CONSTRAINT [PK__Address__3214EC0786301E82] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Address_User] FOREIGN KEY ([User_Id]) REFERENCES [User]([Id])
);
GO

-- 15. Cart Table
CREATE TABLE [Cart] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [User_Id] INT NULL,
    CONSTRAINT [PK__Cart__3214EC07693D4035] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Cart_User] FOREIGN KEY ([User_Id]) REFERENCES [User]([Id])
);
GO

-- 16. User_Promotion Table
CREATE TABLE [User_Promotion] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [User_Id] INT NOT NULL,
    [Promotion_Id] INT NOT NULL,
    [Is_Used] BIT NULL DEFAULT 0,
    [Created_At] DATETIME NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_User_Promotion] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_UserPromotion_User] FOREIGN KEY ([User_Id]) REFERENCES [User]([Id]),
    CONSTRAINT [FK_UserPromotion_Promotion] FOREIGN KEY ([Promotion_Id]) REFERENCES [Promotion]([Id]),
    CONSTRAINT [UQ_User_Promotion] UNIQUE ([User_Id], [Promotion_Id])
);
GO

-- 17. Comment Table
CREATE TABLE [Comment] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [User_Id] INT NULL,
    [Product_Id] INT NULL,
    [Content] NVARCHAR(MAX) NULL,
    [Rating] DECIMAL(2,1) NULL,
    [Create_At] DATETIME NULL,
    CONSTRAINT [PK__Comment__3214EC0717BF7FC5] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Comment_User] FOREIGN KEY ([User_Id]) REFERENCES [User]([Id]),
    CONSTRAINT [FK_Comment_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id])
);
GO

-- 18. Product_Image Table
CREATE TABLE [Product_Image] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Product_Id] INT NULL,
    [Img] NVARCHAR(MAX) NULL,
    [Display_Order] INT NULL,
    CONSTRAINT [PK__Product___3214EC075CD40B33] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ProductImage_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id])
);
GO

-- 19. Product_Specification_Mapping Table
CREATE TABLE [Product_Specification_Mapping] (
    [Product_Id] INT NOT NULL,
    [Attribute_Id] INT NOT NULL,
    [Value] NVARCHAR(255) NULL,
    CONSTRAINT [PK__Product___FEE8BE111ED0FEB1] PRIMARY KEY ([Product_Id], [Attribute_Id]),
    CONSTRAINT [FK_PSMAttributeID_SAId] FOREIGN KEY ([Attribute_Id]) REFERENCES [Specification_Attribute]([Id]),
    CONSTRAINT [FK_ProductSpecificationMapping_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id])
);
GO

-- 20. Import_Receipt Table
CREATE TABLE [Import_Receipt] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Reference_Code] NVARCHAR(20) NULL,
    [Created_By] INT NULL,
    [Import_Status] NVARCHAR(20) NULL,
    [note] NVARCHAR(MAX) NULL,
    [Create_At] DATETIME NULL,
    [Approved_At] DATETIME NULL,
    [Source_File] NVARCHAR(MAX) NULL,
    CONSTRAINT [PK__Import_R__3214EC07C80F2E23] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ImportReceipt_User] FOREIGN KEY ([Created_By]) REFERENCES [User]([Id])
);
GO


-- ==========================================
-- LEVEL 3: Dependencies on Level 2 & below
-- ==========================================

-- 21. Order Table
CREATE TABLE [Order] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [User_Id] INT NULL,
    [Promotion_Id] INT NULL,
    [Total_Amount] DECIMAL(18,2) NULL,
    [Discount_Amount] DECIMAL(18,2) NULL,
    [Address_Id] INT NULL,
    [Status] INT NULL,
    [Payment_Method] INT NULL,
    [Payment_Status] INT NULL,
    [Create_At] DATETIME NULL,
    CONSTRAINT [PK__Order__3214EC07D05D0B7D] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_Order_Address] FOREIGN KEY ([Address_Id]) REFERENCES [Address]([Id]),
    CONSTRAINT [FK_Order_Payment] FOREIGN KEY ([Payment_Method]) REFERENCES [Payment]([Id]),
    CONSTRAINT [FK_Order_PaymentStatus] FOREIGN KEY ([Payment_Status]) REFERENCES [Payment_Status]([Id]),
    CONSTRAINT [FK_Order_Promotion] FOREIGN KEY ([Promotion_Id]) REFERENCES [Promotion]([Id]),
    CONSTRAINT [FK_Order_Status] FOREIGN KEY ([Status]) REFERENCES [Order_Status]([Id]),
    CONSTRAINT [FK_Order_User] FOREIGN KEY ([User_Id]) REFERENCES [User]([Id])
);
GO

-- 22. Cart_Item Table
CREATE TABLE [Cart_Item] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Cart_Id] INT NULL,
    [Product_Id] INT NULL,
    [Quantity] INT NULL,
    CONSTRAINT [PK__Cart_Ite__3214EC07FA5355D1] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_CartItem_Cart] FOREIGN KEY ([Cart_Id]) REFERENCES [Cart]([Id]),
    CONSTRAINT [FK_CartItem_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id])
);
GO

-- 23. Import_Receipt_Detail Table
CREATE TABLE [Import_Receipt_Detail] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Import_Receipt_Id] INT NULL,
    [Product_Id] INT NULL,
    [Quantity_Expected] INT NULL,
    [Quantity_Actual] INT NULL,
    [Unit_Cost] DECIMAL(18,2) NULL,
    [note] NVARCHAR(MAX) NULL,
    CONSTRAINT [PK__Import_R__3214EC079EC25999] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ImportReceiptDetail_ImportReceipt] FOREIGN KEY ([Import_Receipt_Id]) REFERENCES [Import_Receipt]([Id]),
    CONSTRAINT [FK_ImportReceiptDetail_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id])
);
GO


-- ==========================================
-- LEVEL 4: Dependencies on Level 3 & below
-- ==========================================

-- 24. Order_Detail Table
CREATE TABLE [Order_Detail] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Order_Id] INT NULL,
    [Product_Id] INT NULL,
    [Quantity] INT NULL,
    [Unit_Price] DECIMAL(18,2) NULL,
    CONSTRAINT [PK__Order_De__3214EC074536F620] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_OrderDetail_Order] FOREIGN KEY ([Order_Id]) REFERENCES [Order]([Id]),
    CONSTRAINT [FK_OrderDetail_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id])
);
GO

-- 25. Export_Receipt Table
CREATE TABLE [Export_Receipt] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Order_Id] INT NULL,
    [Created_By] INT NULL,
    [Export_Status] NVARCHAR(20) NULL,
    [Note] NVARCHAR(MAX) NULL,
    [Create_At] DATETIME NULL,
    CONSTRAINT [PK__Export_R__3214EC07DC9DF2AA] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ExportReceipt_User] FOREIGN KEY ([Created_By]) REFERENCES [User]([Id]),
    CONSTRAINT [FK_ExportReceipt_Order] FOREIGN KEY ([Order_Id]) REFERENCES [Order]([Id])
);
GO


-- ==========================================
-- LEVEL 5: Dependencies on Level 4 & below
-- ==========================================

-- 26. Export_Receipt_Detail Table
CREATE TABLE [Export_Receipt_Detail] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Export_Receipt_Id] INT NULL,
    [Product_Id] INT NULL,
    [Quantity] INT NULL,
    [Unit_Price] DECIMAL(18,2) NULL,
    CONSTRAINT [PK__Export_R__3214EC075A1B405B] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_ExportReceiptDetail_ExportReceipt] FOREIGN KEY ([Export_Receipt_Id]) REFERENCES [Export_Receipt]([Id]),
    CONSTRAINT [FK_ExportReceiptDetail_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id])
);
GO

-- 27. Stock_Log Table
CREATE TABLE [Stock_Log] (
    [Id] INT IDENTITY(1,1) NOT NULL,
    [Product_Id] INT NULL,
    [Import_Receipt_Id] INT NULL,
    [Export_Receipt_Id] INT NULL,
    [Ref_Type] NVARCHAR(20) NULL,
    [Delta] INT NULL,
    [Stock_Before] INT NULL,
    [Stock_After] INT NULL,
    [Created_At] DATETIME NULL,
    [Supplier_Id] INT NULL,
    CONSTRAINT [PK__Stock_Lo__3214EC0746908AFE] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_StockLog_ExportReceipt] FOREIGN KEY ([Export_Receipt_Id]) REFERENCES [Export_Receipt]([Id]),
    CONSTRAINT [FK_StockLog_ImportReceipt] FOREIGN KEY ([Import_Receipt_Id]) REFERENCES [Import_Receipt]([Id]),
    CONSTRAINT [FK_StockLog_Product] FOREIGN KEY ([Product_Id]) REFERENCES [Product]([Id]),
    CONSTRAINT [FK_SL_S_Supplier_Id] FOREIGN KEY ([Supplier_Id]) REFERENCES [Supplier]([Id])
);
GO
