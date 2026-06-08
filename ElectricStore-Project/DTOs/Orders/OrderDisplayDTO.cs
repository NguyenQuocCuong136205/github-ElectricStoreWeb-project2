using System;
using System.Collections.Generic;

namespace ElectricStore_Project.DTOs.Orders
{
    public class OrderDisplayDTO
    {
        public int Id { get; set; }
        public int? UserId { get; set; }
        public string CustomerName { get; set; } = string.Empty;
        public int? PromotionId { get; set; }
        public string PromotionCode { get; set; } = string.Empty;
        public decimal TotalAmount { get; set; }
        public decimal DiscountAmount { get; set; }
        public decimal FinalAmount => TotalAmount - DiscountAmount;
        public int? AddressId { get; set; }
        public string ShippingAddress { get; set; } = string.Empty;
        public int? StatusId { get; set; }
        public string StatusName { get; set; } = string.Empty;
        public int? PaymentMethodId { get; set; }
        public string PaymentMethodName { get; set; } = string.Empty;
        public int? PaymentStatusId { get; set; }
        public string PaymentStatusName { get; set; } = string.Empty;
        public DateTime? CreateAt { get; set; }
        public string ProductImage { get; set; } = string.Empty;
        public int ProductId { get; set; }
        public List<OrderDetailDisplayDTO> OrderDetails { get; set; } = new List<OrderDetailDisplayDTO>();
    }
}
