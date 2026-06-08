using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using ElectricStore_Project.Models;
using ElectricStore_Project.DTOs.Orders;
using ElectricStore_Project.Repositories.Orders;

namespace ElectricStore_Project.Services.Orders
{
    public class OrderService : IOrderService
    {
        private readonly IOrderRepository _orderRepository;
        private readonly ElectronicStoreContext _context;

        public OrderService(IOrderRepository orderRepository, ElectronicStoreContext context)
        {
            _orderRepository = orderRepository;
            _context = context;
        }

        public async Task<IEnumerable<OrderDisplayDTO>> GetAllOrdersAsync()
        {
            var orders = await _orderRepository.GetAllOrdersAsync();
            return orders.Select(MapToOrderDisplayDTO).ToList();
        }

        public async Task<OrderDisplayDTO?> GetOrderByIdAsync(int id)
        {
            var order = await _orderRepository.GetOrderByIdAsync(id);
            if (order == null) return null;
            return MapToOrderDisplayDTO(order);
        }

        public async Task<IEnumerable<OrderDisplayDTO>> GetOrdersByUserIdAsync(int userId)
        {
            var orders = await _orderRepository.GetOrdersByUserIdAsync(userId);
            return orders.Select(MapToOrderDisplayDTO).ToList();
        }

        public async Task<OrderResultDTO> CreateOrderAsync(CreateOrderDTO createOrderDto)
        {
            // Validate address exists
            var address = await _context.Addresses.FindAsync(createOrderDto.AddressId);
            if (address == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Địa chỉ nhận hàng không tồn tại!" };
            }

            // Validate user exists
            var user = await _context.Users.FindAsync(createOrderDto.UserId);
            if (user == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Người dùng không tồn tại!" };
            }

            // Check stock for all items
            foreach (var item in createOrderDto.Items)
            {
                var product = await _context.Products.FindAsync(item.ProductId);
                if (product == null)
                {
                    return new OrderResultDTO { IsSuccess = false, Message = $"Sản phẩm ID {item.ProductId} không tồn tại!" };
                }

                if ((product.StockQuantity ?? 0) < item.Quantity)
                {
                    return new OrderResultDTO 
                    { 
                        IsSuccess = false, 
                        Message = $"Sản phẩm '{product.Name}' không đủ hàng trong kho (Còn lại: {product.StockQuantity ?? 0})!" 
                    };
                }
            }

            // Calculate total amount
            decimal totalAmount = createOrderDto.Items.Sum(item => item.Quantity * item.UnitPrice);
            decimal discountAmount = 0;

            if (createOrderDto.PromotionId.HasValue)
            {
                var promotion = await _context.Promotions.FindAsync(createOrderDto.PromotionId.Value);
                if (promotion != null && (promotion.IsActive ?? false))
                {
                    if (promotion.DiscountValue.HasValue)
                    {
                        if (promotion.DiscountValue.Value <= 100)
                        {
                            discountAmount = totalAmount * (promotion.DiscountValue.Value / 100);
                        }
                        else
                        {
                            discountAmount = promotion.DiscountValue.Value;
                        }
                    }

                    if (promotion.MaxDiscountAmount.HasValue && discountAmount > promotion.MaxDiscountAmount.Value)
                    {
                        discountAmount = promotion.MaxDiscountAmount.Value;
                    }

                    promotion.UsedCount = (promotion.UsedCount ?? 0) + 1;
                }
            }

            // Create Order
            var order = new Order
            {
                UserId = createOrderDto.UserId,
                PromotionId = createOrderDto.PromotionId,
                TotalAmount = totalAmount,
                DiscountAmount = discountAmount,
                AddressId = createOrderDto.AddressId,
                Status = 1, // 1: Chờ xử lý / Pending
                PaymentMethod = createOrderDto.PaymentMethodId,
                PaymentStatus = 1, // 1: Chưa thanh toán / Unpaid
                CreateAt = DateTime.Now
            };

            // Create ExportReceipt associated with this Order
            var exportReceipt = new ExportReceipt
            {
                CreatedBy = order.UserId,
                ExportStatus = "Completed",
                Note = "Xuất kho tự động cho đơn hàng",
                CreateAt = DateTime.Now
            };

            foreach (var item in createOrderDto.Items)
            {
                order.OrderDetails.Add(new OrderDetail
                {
                    ProductId = item.ProductId,
                    Quantity = item.Quantity,
                    UnitPrice = item.UnitPrice
                });

                // Deduct stock quantity and update sales count
                var product = await _context.Products.FindAsync(item.ProductId);
                if (product != null)
                {
                    int oldStock = product.StockQuantity ?? 0;
                    product.StockQuantity -= item.Quantity;
                    product.SaleCount = (product.SaleCount ?? 0) + item.Quantity;

                    // Add details to export receipt
                    exportReceipt.ExportReceiptDetails.Add(new ExportReceiptDetail
                    {
                        ProductId = item.ProductId,
                        Quantity = item.Quantity,
                        UnitPrice = item.UnitPrice
                    });

                    // Add StockLog for this export
                    exportReceipt.StockLogs.Add(new StockLog
                    {
                        ProductId = item.ProductId,
                        StockBefore = oldStock,
                        StockAfter = product.StockQuantity,
                        Delta = -item.Quantity,
                        RefType = "Export",
                        CreatedAt = DateTime.Now
                    });
                }
            }

            order.ExportReceipts.Add(exportReceipt);

            var result = await _orderRepository.CreateOrderAsync(order);
            if (result)
            {
                return new OrderResultDTO
                {
                    IsSuccess = true,
                    Message = "Đặt hàng thành công!",
                    OrderId = order.Id
                };
            }

            return new OrderResultDTO
            {
                IsSuccess = false,
                Message = "Gặp lỗi trong quá trình xử lý đặt hàng!"
            };
        }

        public async Task<OrderResultDTO> UpdateOrderStatusAsync(int orderId, int statusId)
        {
            var order = await _orderRepository.GetOrderByIdAsync(orderId);
            if (order == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Không tìm thấy đơn hàng!" };
            }

            var status = await _context.OrderStatuses.FindAsync(statusId);
            if (status == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Trạng thái đơn hàng không hợp lệ!" };
            }

            order.Status = statusId;
            var result = await _orderRepository.UpdateOrderAsync(order);
            if (result)
            {
                return new OrderResultDTO { IsSuccess = true, Message = "Cập nhật trạng thái đơn hàng thành công!" };
            }

            return new OrderResultDTO { IsSuccess = false, Message = "Lỗi khi cập nhật trạng thái đơn hàng!" };
        }

        public async Task<OrderResultDTO> UpdatePaymentStatusAsync(int orderId, int paymentStatusId)
        {
            var order = await _orderRepository.GetOrderByIdAsync(orderId);
            if (order == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Không tìm thấy đơn hàng!" };
            }

            var pStatus = await _context.PaymentStatuses.FindAsync(paymentStatusId);
            if (pStatus == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Trạng thái thanh toán không hợp lệ!" };
            }

            order.PaymentStatus = paymentStatusId;
            var result = await _orderRepository.UpdateOrderAsync(order);
            if (result)
            {
                return new OrderResultDTO { IsSuccess = true, Message = "Cập nhật trạng thái thanh toán thành công!" };
            }

            return new OrderResultDTO { IsSuccess = false, Message = "Lỗi khi cập nhật trạng thái thanh toán!" };
        }

        public async Task<OrderResultDTO> CancelOrderAsync(int orderId)
        {
            var order = await _orderRepository.GetOrderByIdAsync(orderId);
            if (order == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Không tìm thấy đơn hàng!" };
            }

            // Check if order is completed or cancelled
            if (order.Status == 4) // Assuming 4 is Completed
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Không thể hủy đơn hàng đã hoàn thành!" };
            }
            if (order.Status == 5) // Assuming 5 is Cancelled
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Đơn hàng đã được hủy trước đó!" };
            }

            // Restore product stock and adjust sale count
            foreach (var detail in order.OrderDetails)
            {
                var product = await _context.Products.FindAsync(detail.ProductId);
                if (product != null)
                {
                    product.StockQuantity += detail.Quantity;
                    product.SaleCount = Math.Max(0, (product.SaleCount ?? 0) - (detail.Quantity ?? 0));
                }
            }

            order.Status = 5; // Set to Cancelled
            var result = await _orderRepository.UpdateOrderAsync(order);
            if (result)
            {
                return new OrderResultDTO { IsSuccess = true, Message = "Hủy đơn hàng thành công!" };
            }

            return new OrderResultDTO { IsSuccess = false, Message = "Lỗi khi hủy đơn hàng!" };
        }

        public async Task<OrderResultDTO> DeleteOrderAsync(int id)
        {
            var order = await _orderRepository.GetOrderByIdAsync(id);
            if (order == null)
            {
                return new OrderResultDTO { IsSuccess = false, Message = "Không tìm thấy đơn hàng!" };
            }

            var result = await _orderRepository.DeleteOrderAsync(id);
            if (result)
            {
                return new OrderResultDTO { IsSuccess = true, Message = "Xóa đơn hàng thành công!" };
            }

            return new OrderResultDTO { IsSuccess = false, Message = "Lỗi khi xóa đơn hàng!" };
        }

        private OrderDisplayDTO MapToOrderDisplayDTO(Order order)
        {
            var firstDetail = order.OrderDetails.FirstOrDefault();
            string firstImg = "";
            int firstProductId = 0;
            if (firstDetail != null)
            {
                firstProductId = firstDetail.ProductId ?? 0;
                if (firstDetail.Product != null && firstDetail.Product.ProductImages != null && firstDetail.Product.ProductImages.Any())
                {
                    firstImg = firstDetail.Product.ProductImages.OrderBy(pi => pi.DisplayOrder).FirstOrDefault()?.Img ?? "";
                }
            }

            return new OrderDisplayDTO
            {
                Id = order.Id,
                UserId = order.UserId,
                CustomerName = order.User != null ? (order.User.FullName ?? "N/A") : "Vãng lai",
                PromotionId = order.PromotionId,
                PromotionCode = order.Promotion != null ? (order.Promotion.Code ?? "") : "",
                TotalAmount = order.TotalAmount ?? 0,
                DiscountAmount = order.DiscountAmount ?? 0,
                AddressId = order.AddressId,
                ShippingAddress = order.Address != null ? (order.Address.FullAddress ?? "Chưa cập nhật") : "Chưa cập nhật",
                StatusId = order.Status,
                StatusName = order.StatusNavigation != null ? (order.StatusNavigation.Type ?? "N/A") : "N/A",
                PaymentMethodId = order.PaymentMethod,
                PaymentMethodName = order.PaymentMethodNavigation != null ? (order.PaymentMethodNavigation.Type ?? "N/A") : "N/A",
                PaymentStatusId = order.PaymentStatus,
                PaymentStatusName = order.PaymentStatusNavigation != null ? (order.PaymentStatusNavigation.Type ?? "N/A") : "N/A",
                CreateAt = order.CreateAt,
                ProductId = firstProductId,
                ProductImage = firstImg,
                OrderDetails = order.OrderDetails.Select(od => new OrderDetailDisplayDTO
                {
                    Id = od.Id,
                    ProductId = od.ProductId ?? 0,
                    ProductName = od.Product != null ? (od.Product.Name ?? "Sản phẩm không tên") : "Sản phẩm không tồn tại",
                    ProductImage = od.Product != null && od.Product.ProductImages != null && od.Product.ProductImages.Any()
                        ? (od.Product.ProductImages.OrderBy(pi => pi.DisplayOrder).FirstOrDefault()?.Img ?? "")
                        : "",
                    Quantity = od.Quantity ?? 0,
                    UnitPrice = od.UnitPrice ?? 0
                }).ToList()
            };
        }
    }
}
