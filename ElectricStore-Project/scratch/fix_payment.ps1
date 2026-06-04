try {
    $connString = "Server=localhost;Database=ElectronicStore;User Id=sa;Password=abc;TrustServerCertificate=True"
    $connection = New-Object System.Data.SqlClient.SqlConnection($connString)
    $connection.Open()
    
    $cmd = $connection.CreateCommand()
    Write-Output "Updating Payment table records with correct Unicode strings..."
    
    $cmd.CommandText = "
        UPDATE [Payment] SET [Type] = N'Thanh toán khi nhận hàng' WHERE [Id] = 4;
        UPDATE [Payment] SET [Type] = N'Chuyển khoản MoMo' WHERE [Id] = 5;
        UPDATE [Payment] SET [Type] = N'Chuyển khoản ZaloPay' WHERE [Id] = 6;
    "
    $rowsAffected = $cmd.ExecuteNonQuery()
    Write-Output "Payment table updated successfully! Rows affected: $rowsAffected"
    
    $connection.Close()
} catch {
    Write-Error $_.Exception.Message
}
