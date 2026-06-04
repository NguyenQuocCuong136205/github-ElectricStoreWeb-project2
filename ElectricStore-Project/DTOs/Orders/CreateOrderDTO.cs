using System.Collections.Generic;

namespace ElectricStore_Project.DTOs.Orders
{
    public class CreateOrderDTO
    {
        public int UserId { get; set; }
        public int? PromotionId { get; set; }
        public int AddressId { get; set; }
        public int PaymentMethodId { get; set; }
        public List<CreateOrderDetailDTO> Items { get; set; } = new List<CreateOrderDetailDTO>();
    }
}
