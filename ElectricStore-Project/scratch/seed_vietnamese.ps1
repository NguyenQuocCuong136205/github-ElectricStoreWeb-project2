try {
    $connString = "Server=localhost;Database=ElectronicStore;User Id=sa;Password=abc;TrustServerCertificate=True"
    $connection = New-Object System.Data.SqlClient.SqlConnection($connString)
    $connection.Open()
    
    # Disable foreign keys temporarily to safely clean up metadata tables if needed
    $cmd = $connection.CreateCommand()
    $cmd.CommandText = "ALTER TABLE [Order] NOCHECK CONSTRAINT FK_Order_Status;"
    $cmd.ExecuteNonQuery()
    
    $cmd.CommandText = "ALTER TABLE [Order] NOCHECK CONSTRAINT FK_Order_PaymentStatus;"
    $cmd.ExecuteNonQuery()

    # Clear and Seed Order_Status
    Write-Output "Re-seeding Order_Status table..."
    $cmd.CommandText = "
        DELETE FROM [Order_Status];
        SET IDENTITY_INSERT [Order_Status] ON;
        INSERT INTO [Order_Status] (Id, [Type]) VALUES 
        (1, N'Chờ xử lý'),
        (2, N'Đã xác nhận'),
        (3, N'Đang chuyển hàng'),
        (4, N'Đang giao hàng'),
        (5, N'Đã hủy'),
        (6, N'Thành công');
        SET IDENTITY_INSERT [Order_Status] OFF;
    "
    $cmd.ExecuteNonQuery()
    Write-Output "Order_Status re-seeded successfully with N'' prefixes!"

    # Clear and Seed Payment_Status
    Write-Output "Re-seeding Payment_Status table..."
    $cmd.CommandText = "
        DELETE FROM [Payment_Status];
        SET IDENTITY_INSERT [Payment_Status] ON;
        INSERT INTO [Payment_Status] (Id, [Type]) VALUES 
        (1, N'Chưa thanh toán'),
        (2, N'Đã thanh toán');
        SET IDENTITY_INSERT [Payment_Status] OFF;
    "
    $cmd.ExecuteNonQuery()
    Write-Output "Payment_Status re-seeded successfully with N'' prefixes!"

    # Re-enable foreign keys
    $cmd.CommandText = "ALTER TABLE [Order] WITH CHECK CHECK CONSTRAINT FK_Order_Status;"
    $cmd.ExecuteNonQuery()
    
    $cmd.CommandText = "ALTER TABLE [Order] WITH CHECK CHECK CONSTRAINT FK_Order_PaymentStatus;"
    $cmd.ExecuteNonQuery()

    $connection.Close()
    Write-Output "All operations completed successfully!"
} catch {
    Write-Error $_.Exception.Message
}
