using System.Collections.Generic;
using System.Threading.Tasks;
using ElectricStore_Project.DTOs.Orders;

namespace ElectricStore_Project.Services.Orders
{
    public interface IOrderService
    {
        Task<IEnumerable<OrderDisplayDTO>> GetAllOrdersAsync();
        Task<OrderDisplayDTO?> GetOrderByIdAsync(int id);
        Task<IEnumerable<OrderDisplayDTO>> GetOrdersByUserIdAsync(int userId);
        Task<OrderResultDTO> CreateOrderAsync(CreateOrderDTO createOrderDto);
        Task<OrderResultDTO> UpdateOrderStatusAsync(int orderId, int statusId);
        Task<OrderResultDTO> UpdatePaymentStatusAsync(int orderId, int paymentStatusId);
        Task<OrderResultDTO> CancelOrderAsync(int orderId);
        Task<OrderResultDTO> DeleteOrderAsync(int id);
    }
}
