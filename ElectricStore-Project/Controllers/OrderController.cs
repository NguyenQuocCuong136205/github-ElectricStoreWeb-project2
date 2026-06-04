using ElectricStore_Project.Services.Orders;
using ElectricStore_Project.Models;
using ElectricStore_Project.DTOs.Orders;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using System.Linq;
using System.Threading.Tasks;

namespace ElectricStore_Project.Controllers
{
    public class OrderController : Controller
    {
        private readonly IOrderService _orderService;
        private readonly ElectronicStoreContext _context;

        public OrderController(IOrderService orderService, ElectronicStoreContext context)
        {
            _orderService = orderService;
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> Index(int id)
        {
            Console.WriteLine($"Fetching orders for user ID: {id} ----------------------------------------------------------");
            var order = await _orderService.GetOrdersByUserIdAsync(id);

            var userName = User.Identity?.Name ?? "Guest";
            ViewBag.UserName = userName;

            if (order == null)
            {
                return NotFound();
            }

            return View(order);
        }

        [HttpPost]
        public async Task<IActionResult> PlaceOrder(string selectedIds, int addressId, int? promotionId, int paymentMethodId = 4)
        {
            var userIdStr = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(userIdStr))
            {
                return Json(new { success = false, message = "Vui lòng đăng nhập!" });
            }
            int userId = int.Parse(userIdStr);

            if (string.IsNullOrEmpty(selectedIds))
            {
                return Json(new { success = false, message = "Không có sản phẩm nào được chọn!" });
            }

            try
            {
                var cartItemIds = selectedIds.Split(',').Select(int.Parse).ToList();

                // Retrieve selected cart items with product details
                var cartItems = await _context.CartItems
                    .Include(ci => ci.Product)
                    .Where(ci => cartItemIds.Contains(ci.Id))
                    .ToListAsync();

                if (!cartItems.Any())
                {
                    return Json(new { success = false, message = "Không tìm thấy sản phẩm hợp lệ trong giỏ hàng!" });
                }

                var createOrderDto = new CreateOrderDTO
                {
                    UserId = userId,
                    AddressId = addressId,
                    PromotionId = promotionId,
                    PaymentMethodId = paymentMethodId,
                    Items = cartItems.Select(ci => new CreateOrderDetailDTO
                    {
                        ProductId = ci.ProductId ?? 0,
                        Quantity = ci.Quantity ?? 0,
                        UnitPrice = ci.Product?.SalePrice ?? 0
                    }).ToList()
                };

                var result = await _orderService.CreateOrderAsync(createOrderDto);

                if (result.IsSuccess)
                {
                    _context.CartItems.RemoveRange(cartItems);

                    if (promotionId.HasValue)
                    {
                        var userPromo = await _context.UserPromotions
                            .FirstOrDefaultAsync(up => up.UserId == userId && up.PromotionId == promotionId.Value);
                        if (userPromo != null)
                        {
                            userPromo.IsUsed = true;
                        }
                    }

                    await _context.SaveChangesAsync();

                    return Json(new { success = true, message = "Đặt hàng thành công!", orderId = result.OrderId });
                }

                return Json(new { success = false, message = result.Message });
            }
            catch (System.Exception ex)
            {
                return Json(new { success = false, message = "Có lỗi xảy ra: " + ex.Message });
            }
        }
    }
}
