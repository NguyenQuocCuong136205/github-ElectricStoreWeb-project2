namespace ElectricStore_Project.DTOs.Orders
{
    public class CreateOrderDetailDTO
    {
        public int ProductId { get; set; }
        public int Quantity { get; set; }
        public decimal UnitPrice { get; set; }
    }
}
