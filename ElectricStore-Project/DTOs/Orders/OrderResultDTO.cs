namespace ElectricStore_Project.DTOs.Orders
{
    public class OrderResultDTO
    {
        public bool IsSuccess { get; set; }
        public string Message { get; set; } = string.Empty;
        public int? OrderId { get; set; }
    }
}
