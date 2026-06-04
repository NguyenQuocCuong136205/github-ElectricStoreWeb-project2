try {
    $connString = "Server=localhost;Database=ElectronicStore;User Id=sa;Password=abc;TrustServerCertificate=True"
    $connection = New-Object System.Data.SqlClient.SqlConnection($connString)
    $connection.Open()
    
    # Check if Order_Status is empty, if so, insert statuses
    $cmd = $connection.CreateCommand()
    $cmd.CommandText = "SELECT COUNT(*) FROM Order_Status"
    $count = $cmd.ExecuteScalar()
    if ($count -eq 0) {
        Write-Output "Seeding Order_Status..."
        $cmd.CommandText = "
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
        Write-Output "Order_Status seeded successfully!"
    } else {
        Write-Output "Order_Status already has data."
    }

    # Check if Payment_Status is empty, if so, insert statuses
    $cmd2 = $connection.CreateCommand()
    $cmd2.CommandText = "SELECT COUNT(*) FROM Payment_Status"
    $pcount = $cmd2.ExecuteScalar()
    if ($pcount -eq 0) {
        Write-Output "Seeding Payment_Status..."
        $cmd2.CommandText = "
            SET IDENTITY_INSERT [Payment_Status] ON;
            INSERT INTO [Payment_Status] (Id, [Type]) VALUES 
            (1, N'Chưa thanh toán'),
            (2, N'Đã thanh toán');
            SET IDENTITY_INSERT [Payment_Status] OFF;
        "
        $cmd2.ExecuteNonQuery()
        Write-Output "Payment_Status seeded successfully!"
    } else {
        Write-Output "Payment_Status already has data."
    }
    
    $connection.Close()
} catch {
    Write-Error $_.Exception.Message
}
