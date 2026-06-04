[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
try {
    $connString = "Server=localhost;Database=ElectronicStore;User Id=sa;Password=abc;TrustServerCertificate=True"
    $connection = New-Object System.Data.SqlClient.SqlConnection($connString)
    $connection.Open()
    
    $tables = @("Order_Status", "Payment", "Payment_Status")
    foreach ($t in $tables) {
        $command = $connection.CreateCommand()
        $command.CommandText = "SELECT COUNT(*) FROM [$t]"
        $count = $command.ExecuteScalar()
        Write-Output "$t has $count rows:"
        
        if ($count -gt 0) {
            $command2 = $connection.CreateCommand()
            $command2.CommandText = "SELECT * FROM [$t]"
            $reader = $command2.ExecuteReader()
            while ($reader.Read()) {
                $id = $reader[0].ToString()
                $type = $reader[1].ToString()
                Write-Output "  -> $id : $type"
            }
            $reader.Close()
        }
    }
    
    $connection.Close()
} catch {
    Write-Error $_.Exception.Message
}
