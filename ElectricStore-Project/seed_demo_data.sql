-- ============================================================================
-- SQL Server Seed Script for Demo Data
-- Sets up Country, Brand, Category, Supplier, Specification_Attribute, 
-- Product, and Product_Specification_Mapping tables with premium, realistic data.
-- ============================================================================

USE [ElectronicStore]; -- Adjust database name if yours is different
GO

PRINT 'Starting data seeding...';

-- 1. Disable all foreign key constraints to allow safe deletion and seeding
DECLARE @sql NVARCHAR(MAX) = N'';
SELECT @sql += 'ALTER TABLE ' + QUOTENAME(s.name) + '.' + QUOTENAME(t.name) + ' NOCHECK CONSTRAINT ALL; '
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id = s.schema_id;
EXEC sp_executesql @sql;
PRINT 'Disabled foreign key constraints.';

-- 2. Clean up existing demo data to avoid primary key / duplicate errors on re-run
DELETE FROM [Product_Specification_Mapping];
DELETE FROM [Product];
DELETE FROM [Specification_Attribute];
DELETE FROM [Supplier];
DELETE FROM [Category];
DELETE FROM [Brand];
DELETE FROM [Country];
PRINT 'Cleaned up old data in target tables.';

-- ==========================================================
-- 3. Seed Country
-- ==========================================================
SET IDENTITY_INSERT [Country] ON;
INSERT INTO [Country] ([Id], [Country]) VALUES
(1, N'Việt Nam'),
(2, N'Trung Quốc'),
(3, N'Hàn Quốc'),
(4, N'Mỹ'),
(5, N'Nhật Bản'),
(6, N'Thái Lan');
SET IDENTITY_INSERT [Country] OFF;
PRINT 'Seeded Country table.';

-- ==========================================================
-- 4. Seed Brand
-- ==========================================================
SET IDENTITY_INSERT [Brand] ON;
INSERT INTO [Brand] ([Id], [Brand_Name]) VALUES
(1, N'Apple'),
(2, N'Samsung'),
(3, N'Sony'),
(4, N'LG'),
(5, N'Asus'),
(6, N'Xiaomi'),
(7, N'Panasonic'),
(8, N'Dell'),
(9, N'Anker');
SET IDENTITY_INSERT [Brand] OFF;
PRINT 'Seeded Brand table.';

-- ==========================================================
-- 5. Seed Category
-- ==========================================================
SET IDENTITY_INSERT [Category] ON;
INSERT INTO [Category] ([Id], [Name]) VALUES
(1, N'Điện thoại'),
(2, N'Laptop'),
(3, N'Tivi'),
(4, N'Tủ lạnh'),
(5, N'Máy giặt'),
(6, N'Phụ kiện');
SET IDENTITY_INSERT [Category] OFF;
PRINT 'Seeded Category table.';

-- ==========================================================
-- 6. Seed Supplier
-- ==========================================================
SET IDENTITY_INSERT [Supplier] ON;
INSERT INTO [Supplier] ([Id], [Name], [Address], [Phone], [Email]) VALUES
(1, N'Công ty Cổ phần Thế Giới Số (Digiworld)', N'195 Nguyễn Văn Trỗi, Phú Nhuận, TP.HCM', N'02873088888', N'info@digiworld.com.vn'),
(2, N'Công ty Cổ phần Dịch vụ Phân phối Tổng hợp Dầu khí (PSD)', N'Lầu 6, Tòa nhà PetroVietnam, Q.1, TP.HCM', N'02839115568', N'contact@psd.com.vn');
SET IDENTITY_INSERT [Supplier] OFF;
PRINT 'Seeded Supplier table.';

-- ==========================================================
-- 7. Seed Specification_Attribute
-- ==========================================================
SET IDENTITY_INSERT [Specification_Attribute] ON;
INSERT INTO [Specification_Attribute] ([Id], [Category_Id], [Name]) VALUES
-- Category 1: Điện thoại (1 - 8)
(1, 1, N'Màn hình'),
(2, 1, N'Hệ điều hành'),
(3, 1, N'Camera sau'),
(4, 1, N'Camera trước'),
(5, 1, N'Chipset (CPU)'),
(6, 1, N'RAM'),
(7, 1, N'Bộ nhớ trong'),
(8, 1, N'Pin, Sạc'),

-- Category 2: Laptop (9 - 15)
(9, 2, N'Màn hình'),
(10, 2, N'CPU'),
(11, 2, N'Card đồ họa'),
(12, 2, N'RAM'),
(13, 2, N'Ổ cứng'),
(14, 2, N'Trọng lượng'),
(15, 2, N'Hệ điều hành'),

-- Category 3: Tivi (16 - 20)
(16, 3, N'Kích cỡ màn hình'),
(17, 3, N'Độ phân giải'),
(18, 3, N'Loại tivi'),
(19, 3, N'Công nghệ hình ảnh'),
(20, 3, N'Công nghệ âm thanh'),

-- Category 4: Tủ lạnh (21 - 25)
(21, 4, N'Kiểu tủ'),
(22, 4, N'Dung tích sử dụng'),
(23, 4, N'Công nghệ Inverter'),
(24, 4, N'Công nghệ làm lạnh'),
(25, 4, N'Chất liệu khay ngăn'),

-- Category 5: Máy giặt (26 - 30)
(26, 5, N'Loại máy giặt'),
(27, 5, N'Khối lượng giặt'),
(28, 5, N'Công nghệ tiết kiệm điện'),
(29, 5, N'Động cơ'),
(30, 5, N'Công nghệ giặt'),

-- Category 6: Phụ kiện (31 - 34)
(31, 6, N'Loại phụ kiện'),
(32, 6, N'Kết nối'),
(33, 6, N'Chiều dài dây (nếu có)'),
(34, 6, N'Tương thích');
SET IDENTITY_INSERT [Specification_Attribute] OFF;
PRINT 'Seeded Specification_Attribute table.';

-- ==========================================================
-- 8. Seed Product
-- ==========================================================
SET IDENTITY_INSERT [Product] ON;
INSERT INTO [Product] (
    [Id], [Category_Id], [Brand_Id], [Name], 
    [Sale_Price], [Import_Price], [OriginalPrice], 
    [Made_In], [Stock_Quantity], [Rating], [Description], 
    [Is_Active], [Supplier_Id], [SaleCount], 
    [InstallmentTag], [Gift]
) VALUES
-- Phones (Category 1)
(1, 1, 1, N'iPhone 15 Pro Max 256GB', 
 29490000.00, 26000000.00, 34990000.00, 
 2, 50, 4.8, N'iPhone 15 Pro Max sở hữu khung sườn Titan bền bỉ, chip A17 Pro mạnh mẽ, nút Action mới cùng camera zoom quang học 5x cực kỳ đẳng cấp.', 
 1, 1, 120, N'Trả góp 0%', N'Tặng củ sạc nhanh 20W + Giảm 50% khi mua ốp lưng MagSafe'),

(2, 1, 2, N'Samsung Galaxy S24 Ultra 256GB', 
 26990000.00, 23000000.00, 33990000.00, 
 1, 45, 4.7, N'Samsung Galaxy S24 Ultra mở ra kỷ nguyên trí tuệ nhân tạo Galaxy AI, camera độ phân giải 200MP cùng bút S Pen đa năng tích hợp.', 
 1, 1, 85, N'Trả góp 0%', N'Tặng bao da Smart View chính hãng + Voucher trị giá 1.000.000đ'),

(3, 1, 6, N'Xiaomi 14 Ultra 5G 512GB', 
 29990000.00, 25000000.00, 32990000.00, 
 2, 20, 4.9, N'Xiaomi 14 Ultra mang đến cụm 4 camera Leica cảm biến lớn 1 inch, thấu kính quang học Leica Summilux hàng đầu mang lại chất lượng nhiếp ảnh vượt trội.', 
 1, 2, 30, N'Trả góp 0%', N'Tặng đế sạc nhanh không dây 80W + Bộ ốp lưng da nhiếp ảnh chuyên nghiệp'),

-- Laptops (Category 2)
(4, 2, 1, N'MacBook Pro 14 M3 Pro 18GB/512GB', 
 48990000.00, 44000000.00, 49990000.00, 
 2, 25, 4.8, N'MacBook Pro 14 inch trang bị chip M3 Pro kiến trúc 3nm thế hệ mới, màn hình Liquid Retina XDR sắc nét cùng thời lượng pin lên đến 18 tiếng liên tục.', 
 1, 1, 40, N'Trả góp 0%', N'Tặng túi chống sốc cao cấp + Chuột không dây Silent'),

(5, 2, 5, N'ASUS ROG Zephyrus G14 OLED 2024', 
 45990000.00, 41000000.00, 49990000.00, 
 2, 15, 4.7, N'ASUS ROG Zephyrus G14 là chiếc laptop gaming cao cấp siêu mỏng nhẹ, trang bị màn hình OLED 3K 120Hz rực rỡ và card đồ họa RTX 4060 cực mạnh.', 
 1, 2, 18, N'Trả góp 0%', N'Tặng Balo ROG Ranger + Chuột gaming ROG Strix Impact III'),

(6, 2, 8, N'Dell XPS 13 Plus 9320 Core i7', 
 39990000.00, 35000000.00, 45990000.00, 
 2, 12, 4.6, N'Dell XPS 13 Plus đại diện cho thiết kế tương lai với hàng phím chức năng cảm ứng mượt mà, bàn di chuột tàng hình và hiệu năng xử lý cực cao.', 
 1, 2, 10, N'Trả góp 0%', N'Tặng Hub chuyển đổi đa năng Type-C + Bao da XPS cao cấp'),

-- TVs (Category 3)
(7, 3, 2, N'Smart TV Neo QLED Samsung 4K 65 inch QA65QN85C', 
 25490000.00, 21500000.00, 32900000.00, 
 1, 30, 4.7, N'Tivi Samsung Neo QLED sở hữu công nghệ đèn nền Quantum Mini LED kiểm soát độ sáng tối ưu, mang lại chất lượng hiển thị chân thực đến từng chi tiết.', 
 1, 1, 50, N'Trả góp 0%', N'Tặng Loa Soundbar Samsung + Gói ứng dụng giải trí 1 năm miễn phí'),

(8, 3, 3, N'Google Tivi Sony 4K 55 inch KD-55X75K', 
 10990000.00, 9200000.00, 14900000.00, 
 6, 40, 4.6, N'Tivi Sony 4K với bộ xử lý X1 4K HDR mang lại màu sắc rực rỡ, âm thanh rõ ràng sống động, cùng kho ứng dụng Google TV phong phú.', 
 1, 1, 95, N'Trả góp 0%', N'Tặng gói xem phim Galaxy Play cao cấp 6 tháng + Lắp đặt miễn phí tận nhà'),

-- Fridges (Category 4)
(9, 4, 4, N'Tủ lạnh LG Side by Side Inverter 635 lít GR-D257JS', 
 16990000.00, 14000000.00, 22990000.00, 
 2, 20, 4.8, N'Tủ lạnh LG Side by Side dung tích lớn 635L, lấy nước ngoài không cần nối ống tiện lợi cùng hệ thống làm lạnh Door Cooling làm lạnh cực nhanh.', 
 1, 1, 25, N'Trả góp 0%', N'Tặng nồi chiên không dầu Lock&Lock 5.2L trị giá 2.500.000đ'),

(10, 4, 7, N'Tủ lạnh Panasonic Inverter 322 lít NR-BV360WSVN', 
 11490000.00, 9800000.00, 13990000.00, 
 1, 28, 4.7, N'Tủ lạnh Panasonic ngăn đá dưới sở hữu ngăn đông mềm Prime Fresh+ giúp bảo quản thịt cá tươi ngon trọn vị suốt 7 ngày mà không cần rã đông.', 
 1, 1, 45, N'Trả góp 0%', N'Tặng Voucher mua sắm trị giá 500.000đ'),

-- Washing Machines (Category 5)
(11, 5, 4, N'Máy giặt LG AI DD Inverter 10 kg FV1410S4W', 
 9490000.00, 8000000.00, 12990000.00, 
 1, 35, 4.7, N'Máy giặt lồng ngang LG tích hợp trí tuệ nhân tạo AI DD tự động phát hiện khối lượng và chất liệu vải để đưa ra chương trình giặt bảo vệ quần áo tối ưu.', 
 1, 1, 60, N'Trả góp 0%', N'Tặng giỏ đựng đồ giặt cao cấp + Bộ nước giặt xả OMO Matic'),

-- Accessories (Category 6)
(12, 6, 1, N'Tai nghe Bluetooth AirPods Pro Gen 2 USB-C', 
 5690000.00, 4800000.00, 6190000.00, 
 2, 100, 4.9, N'AirPods Pro 2 trang bị chip H2 cho hiệu năng chống ồn chủ động ANC tăng gấp 2 lần, hộp sạc MagSafe hỗ trợ cổng USB-C và tìm kiếm chính xác.', 
 1, 1, 250, N'Hỗ trợ trả góp', N'Tặng bao da silicon bảo vệ hộp sạc cao cấp'),

(13, 6, 9, N'Củ sạc nhanh Anker GaNPrime 65W 3 cổng A2668', 
 990000.00, 700000.00, 1300000.00, 
 2, 150, 4.8, N'Củ sạc Anker 65W siêu nhỏ gọn sử dụng công nghệ GaNPrime độc quyền, sạc nhanh cùng lúc 3 thiết bị an toàn và ổn định.', 
 1, 2, 350, N'', N'Bảo hành chính hãng 18 tháng đổi mới toàn quốc'),

(14, 6, 5, N'Chuột Gaming không dây ASUS ROG Harpe Ace Aim Lab', 
 2790000.00, 2200000.00, 3290000.00, 
 2, 40, 4.8, N'Chuột gaming siêu nhẹ chỉ 54g được tối ưu hóa cùng Aim Lab đem đến trải nghiệm di chuột mượt mà và độ chính xác tuyệt đối cho game thủ Esport.', 
 1, 2, 45, N'', N'Tặng bộ Grip Tape chống trượt chính hãng ASUS ROG'),

(15, 6, 3, N'Loa Bluetooth di động Sony SRS-XE200', 
 1890000.00, 1500000.00, 2490000.00, 
 2, 60, 4.7, N'Loa di động Sony kháng nước bụi IP67 cực bền bỉ, tích hợp bộ khuếch tán dạng thẳng giúp truyền tải âm thanh rộng hơn và thời lượng pin 16 tiếng.', 
 1, 1, 90, N'', N'Tặng túi chống sốc đựng loa Sony chính hãng');
SET IDENTITY_INSERT [Product] OFF;
PRINT 'Seeded Product table.';

-- ==========================================================
-- 9. Seed Product_Specification_Mapping
-- ==========================================================
INSERT INTO [Product_Specification_Mapping] ([Product_Id], [Attribute_Id], [Value]) VALUES
-- Phone 1: iPhone 15 Pro Max (Product 1, Attr 1 - 8)
(1, 1, N'6.7 inch, Super Retina XDR OLED, 120Hz, Dynamic Island'),
(1, 2, N'iOS 17 (Cập nhật lâu dài)'),
(1, 3, N'Chính 48 MP & Phụ 12 MP, 12 MP (Zoom quang 5x)'),
(1, 4, N'12 MP (TrueDepth)'),
(1, 5, N'Apple A17 Pro (3nm, 6 nhân)'),
(1, 6, N'8 GB LPDDR5X'),
(1, 7, N'256 GB'),
(1, 8, N'4422 mAh, Sạc nhanh 20W, Sạc không dây MagSafe'),

-- Phone 2: Samsung S24 Ultra (Product 2, Attr 1 - 8)
(2, 1, N'6.8 inch, Dynamic AMOLED 2X, QHD+, 120Hz, Gorilla Armor'),
(2, 2, N'Android 14 (Giao diện One UI 6.1)'),
(2, 3, N'200 MP + 50 MP + 12 MP + 10 MP (Zoom quang 5x & 10x)'),
(2, 4, N'12 MP'),
(2, 5, N'Snapdragon 8 Gen 3 for Galaxy (4nm)'),
(2, 6, N'12 GB'),
(2, 7, N'256 GB'),
(2, 8, N'5000 mAh, Sạc nhanh 45W, Sạc không dây'),

-- Phone 3: Xiaomi 14 Ultra (Product 3, Attr 1 - 8)
(3, 1, N'6.73 inch, LTPO AMOLED, WQHD+, 120Hz, Dolby Vision'),
(3, 2, N'Xiaomi HyperOS (Nền tảng Android 14)'),
(3, 3, N'4 camera 50 MP Leica (Cảm biến chính 1 inch LYT-900)'),
(3, 4, N'32 MP'),
(3, 5, N'Snapdragon 8 Gen 3 (4nm)'),
(3, 6, N'16 GB LPDDR5X'),
(3, 7, N'512 GB UFS 4.0'),
(3, 8, N'5000 mAh, Sạc nhanh 90W, Sạc không dây 80W'),

-- Laptop 1: MacBook Pro (Product 4, Attr 9 - 15)
(4, 9, N'14.2 inch Liquid Retina XDR, 3024 x 1964, 120Hz'),
(4, 10, N'Apple M3 Pro (11 nhân CPU, 14 nhân GPU)'),
(4, 11, N'Apple M3 Pro GPU (14-core)'),
(4, 12, N'18 GB Unified Memory'),
(4, 13, N'SSD 512 GB siêu tốc'),
(4, 14, N'1.61 kg'),
(4, 15, N'macOS Sonoma (hoặc mới hơn)'),

-- Laptop 2: Asus ROG Zephyrus G14 (Product 5, Attr 9 - 15)
(5, 9, N'14 inch OLED, 3K (2880 x 1800), 120Hz, 100% DCI-P3'),
(5, 10, N'AMD Ryzen 9 8945HS (8 nhân 16 luồng, up to 5.2GHz)'),
(5, 11, N'NVIDIA GeForce RTX 4060 8GB GDDR6 (Mux Switch)'),
(5, 12, N'16 GB LPDDR5X 6400MHz dual-channel'),
(5, 13, N'SSD 1 TB NVMe PCIe 4.0'),
(5, 14, N'1.50 kg (Vỏ nhôm CNC siêu mỏng)'),
(5, 15, N'Windows 11 Home bản quyền'),

-- Laptop 3: Dell XPS 13 Plus (Product 6, Attr 9 - 15)
(6, 9, N'13.4 inch OLED 3.5K (3456 x 2160) Touch, gương chống chói'),
(6, 10, N'Intel Core i7-1360P (12 nhân 16 luồng, up to 5.0GHz)'),
(6, 11, N'Intel Iris Xe Graphics'),
(6, 12, N'16 GB LPDDR5 6000MHz'),
(6, 13, N'SSD 512 GB PCIe NVMe M.2'),
(6, 14, N'1.26 kg'),
(6, 15, N'Windows 11 Home'),

-- TV 1: Samsung Neo QLED (Product 7, Attr 16 - 20)
(7, 16, N'65 inch'),
(7, 17, N'4K Ultra HD (3840 x 2160)'),
(7, 18, N'Smart TV Neo QLED'),
(7, 19, N'Quantum Matrix Technology, Neo Quantum HDR, Real Depth Enhancer'),
(7, 20, N'Dolby Atmos, OTS Lite, Q-Symphony, Công suất loa 60W'),

-- TV 2: Sony Google TV (Product 8, Attr 16 - 20)
(8, 16, N'55 inch'),
(8, 17, N'4K Ultra HD (3840 x 2160)'),
(8, 18, N'Google Tivi LED'),
(8, 19, N'Bộ xử lý 4K Processor X1, Live Color, 4K X-Reality PRO'),
(8, 20, N'Dolby Audio, Clear Phase, Công suất loa 20W'),

-- Fridge 1: LG Side by Side (Product 9, Attr 21 - 25)
(9, 21, N'Side by Side (Tủ lớn 2 cánh bên)'),
(9, 22, N'635 lít (Ngăn đông 219L, Ngăn lạnh 416L)'),
(9, 23, N'Linear Inverter tiết kiệm điện tối ưu, vận hành êm ái'),
(9, 24, N'Door Cooling làm lạnh nhanh từ cánh cửa tủ, Multi Air Flow'),
(9, 25, N'Kính chịu lực chịu tải cao'),

-- Fridge 2: Panasonic Bottom Freezer (Product 10, Attr 21 - 25)
(10, 21, N'Ngăn đá dưới (Bottom Freezer) hiện đại'),
(10, 22, N'322 lít (Ngăn đông 97L, Ngăn lạnh 225L)'),
(10, 23, N'Inverter kết hợp cảm biến Econavi thông minh tự học thói quen'),
(10, 24, N'Panorama làm lạnh đa chiều nhanh và đều'),
(10, 25, N'Kính chịu lực cao cấp'),

-- Washing Machine 1: LG AI DD (Product 11, Attr 26 - 30)
(11, 26, N'Máy giặt cửa trước, Lồng giặt ngang'),
(11, 27, N'10 kg (Phù hợp gia đình 5 - 7 người)'),
(11, 28, N'Inverter tiết kiệm điện nước tối ưu'),
(11, 29, N'Truyền động trực tiếp bằng công nghệ AI DD siêu êm'),
(11, 30, N'Giặt hơi nước Steam diệt khuẩn, Giặt 6 chuyển động Motion bảo vệ vải'),

-- Accessories 1: AirPods Pro 2 (Product 12, Attr 31 - 34)
(12, 31, N'Tai nghe Bluetooth True Wireless'),
(12, 32, N'Bluetooth 5.3, chip Apple H2'),
(12, 33, N'Không dây (Wireless)'),
(12, 34, N'Hỗ trợ tốt nhất cho iOS, iPadOS, macOS; tương thích Android'),

-- Accessories 2: Anker Charger (Product 13, Attr 31 - 34)
(13, 31, N'Củ sạc nhanh công nghệ GaN'),
(13, 32, N'2 cổng USB-C, 1 cổng USB-A (Sạc nhanh PowerIQ 4.0)'),
(13, 33, N'Không kèm dây cáp'),
(13, 34, N'Laptop, Tablet, iPhone, Samsung và các thiết bị di động khác'),

-- Accessories 3: ASUS ROG Mouse (Product 14, Attr 31 - 34)
(14, 31, N'Chuột Gaming không dây siêu nhẹ (54 gram)'),
(14, 32, N'ROG SpeedNova Wireless 2.4GHz, Bluetooth, USB có dây'),
(14, 33, N'Cáp sạc kiêm truyền dữ liệu ROG Paracord dài 2.0m'),
(14, 34, N'Windows 10/11, macOS 10.15 trở lên'),

-- Accessories 4: Sony Speaker (Product 15, Attr 31 - 34)
(15, 31, N'Loa Bluetooth di động chống nước'),
(15, 32, N'Bluetooth 5.2, hỗ trợ Codec SBC, AAC, LDAC cao cấp'),
(15, 33, N'Không dây'),
(15, 34, N'Các dòng thiết bị hỗ trợ kết nối Bluetooth phát âm thanh');
PRINT 'Seeded Product_Specification_Mapping table.';

-- ==========================================================
-- 10. Re-enable foreign key constraints
-- ==========================================================
SET @sql = N'';
SELECT @sql += 'ALTER TABLE ' + QUOTENAME(s.name) + '.' + QUOTENAME(t.name) + ' WITH CHECK CHECK CONSTRAINT ALL; '
FROM sys.tables t
JOIN sys.schemas s ON t.schema_id = s.schema_id;
EXEC sp_executesql @sql;

PRINT 'Re-enabled foreign key constraints.';
PRINT 'Seeding completed successfully!';
GO
