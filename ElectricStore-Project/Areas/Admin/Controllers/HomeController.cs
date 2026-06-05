using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ElectricStore_Project.Models;
using ElectricStore_Project.Repositories;
using ElectricStore_Project.Repositories.Products;
using ElectricStore_Project.Services.Products;
using ElectricStore_Project.Services.Orders;

namespace ElectricStore_Project.Areas.Admin.Controllers
{
    [Area("Admin")]
    public class HomeController : Controller
    {
        private readonly IProductService productService;
        private readonly IOrderService _orderService;
        private readonly ElectronicStoreContext _context;

        public HomeController(IProductService productService, IOrderService orderService, ElectronicStoreContext context)
        { 
            this.productService = productService;
            _orderService = orderService;
            _context = context;
        }

        public async Task<IActionResult> Index()
        {
            var orders = await _context.Orders
                .Include(o => o.StatusNavigation)
                .Include(o => o.User)
                .Include(o => o.Address)
                .Include(o => o.PaymentMethodNavigation)
                .OrderByDescending(o => o.CreateAt)
                .ToListAsync();

            ViewBag.TotalOrders = orders.Count;
            ViewBag.PendingOrders = orders.Count(o => o.Status == 1);
            ViewBag.ConfirmedOrders = orders.Count(o => o.Status == 2);
            ViewBag.ShippingOrders = orders.Count(o => o.Status == 3);
            ViewBag.DeliveringOrders = orders.Count(o => o.Status == 4);
            ViewBag.CancelledOrders = orders.Count(o => o.Status == 5);
            ViewBag.SuccessOrders = orders.Count(o => o.Status == 6);
            
            ViewBag.TotalRevenue = orders
                .Where(o => o.Status == 6)
                .Sum(o => (o.TotalAmount ?? 0) - (o.DiscountAmount ?? 0));

            return View(orders);
        }

        [HttpPost]
        public async Task<IActionResult> UpdateOrderStatus(int orderId, int statusId)
        {
            var result = await _orderService.UpdateOrderStatusAsync(orderId, statusId);
            return Json(result);
        }

        [HttpPost]
        public async Task<IActionResult> UpdatePaymentStatus(int orderId, int paymentStatusId)
        {
            var result = await _orderService.UpdatePaymentStatusAsync(orderId, paymentStatusId);
            return Json(result);
        }

        [HttpPost]
        public async Task<IActionResult> CancelOrder(int orderId)
        {
            var result = await _orderService.CancelOrderAsync(orderId);
            return Json(result);
        }

        [HttpGet]
        public IActionResult ImportReceipt()
        {
            return View();
        }

        public class ImportItemModel
        {
            public int ProductId { get; set; }
            public int Quantity { get; set; }
            public decimal UnitCost { get; set; }
        }

        [HttpPost]
        public async Task<IActionResult> SubmitImportReceipt([FromBody] List<ImportItemModel> items, string note)
        {
            if (items == null || !items.Any())
            {
                return Json(new { success = false, message = "Danh sách sản phẩm nhập kho trống!" });
            }

            try
            {
                // Create ImportReceipt with Pending status
                var receipt = new ImportReceipt
                {
                    ReferenceCode = "IR-" + DateTime.Now.ToString("yyyyMMddHHmmss"),
                    CreateAt = DateTime.Now,
                    ApprovedAt = null,
                    ImportStatus = "Pending",
                    Note = string.IsNullOrWhiteSpace(note) ? "Nhập hàng bổ sung tồn kho" : note
                };

                _context.ImportReceipts.Add(receipt);
                await _context.SaveChangesAsync();

                foreach (var item in items)
                {
                    // Create ImportReceiptDetail
                    var detail = new ImportReceiptDetail
                    {
                        ImportReceiptId = receipt.Id,
                        ProductId = item.ProductId,
                        QuantityExpected = item.Quantity,
                        QuantityActual = item.Quantity,
                        UnitCost = item.UnitCost,
                        Note = "Nhập kho bổ sung"
                    };
                    _context.ImportReceiptDetails.Add(detail);
                }

                await _context.SaveChangesAsync();
                return Json(new { success = true, message = "Tạo phiếu nhập thành công! Vui lòng chuyển sang trang Xác nhận nhập kho để phê duyệt.", referenceCode = receipt.ReferenceCode });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Có lỗi xảy ra: " + ex.Message });
            }
        }

        [HttpGet]
        public async Task<IActionResult> ConfirmImport()
        {
            var pendingReceipts = await _context.ImportReceipts
                .Include(r => r.ImportReceiptDetails)
                    .ThenInclude(d => d.Product)
                .Where(r => r.ImportStatus == "Pending")
                .OrderByDescending(r => r.CreateAt)
                .ToListAsync();

            return View(pendingReceipts);
        }

        public class ApproveImportAdjustmentModel
        {
            public int ProductId { get; set; }
            public int QuantityActual { get; set; }
        }

        [HttpPost]
        public async Task<IActionResult> ApproveImportReceipt(int receiptId, [FromBody] List<ApproveImportAdjustmentModel> adjustments)
        {
            var receipt = await _context.ImportReceipts
                .Include(r => r.ImportReceiptDetails)
                .FirstOrDefaultAsync(r => r.Id == receiptId);

            if (receipt == null)
            {
                return Json(new { success = false, message = "Không tìm thấy phiếu nhập kho!" });
            }

            if (receipt.ImportStatus != "Pending")
            {
                return Json(new { success = false, message = "Phiếu nhập kho này đã được duyệt hoặc không ở trạng thái Chờ xử lý!" });
            }

            if (adjustments == null)
            {
                adjustments = new List<ApproveImportAdjustmentModel>();
            }

            try
            {
                receipt.ImportStatus = "Completed";
                receipt.ApprovedAt = DateTime.Now;

                var remainingItems = new List<object>();

                foreach (var detail in receipt.ImportReceiptDetails)
                {
                    if (detail.ProductId.HasValue)
                    {
                        var product = await _context.Products.FindAsync(detail.ProductId.Value);
                        if (product != null)
                        {
                            var adjustment = adjustments.FirstOrDefault(a => a.ProductId == detail.ProductId.Value);
                            int actualQty = adjustment != null ? adjustment.QuantityActual : (detail.QuantityExpected ?? 0);

                            // Clamp actual quantity between 0 and expected quantity
                            if (actualQty < 0) actualQty = 0;
                            if (actualQty > (detail.QuantityExpected ?? 0)) actualQty = detail.QuantityExpected ?? 0;

                            detail.QuantityActual = actualQty;

                            int oldStock = product.StockQuantity ?? 0;
                            int newStock = oldStock + actualQty;

                            // Update stock and import price
                            product.StockQuantity = newStock;
                            if (detail.UnitCost.HasValue && detail.UnitCost.Value > 0)
                            {
                                product.ImportPrice = detail.UnitCost.Value;
                            }

                            // Create StockLog only if actualQty > 0
                            if (actualQty > 0)
                            {
                                var stockLog = new StockLog
                                {
                                    ProductId = detail.ProductId.Value,
                                    ImportReceiptId = receipt.Id,
                                    StockBefore = oldStock,
                                    StockAfter = newStock,
                                    Delta = actualQty,
                                    RefType = "Import",
                                    CreatedAt = DateTime.Now
                                };
                                _context.StockLogs.Add(stockLog);
                            }

                            // Calculate remaining quantity to put back to queue
                            int remainingQty = (detail.QuantityExpected ?? 0) - actualQty;
                            if (remainingQty > 0)
                            {
                                remainingItems.Add(new
                                {
                                    id = product.Id,
                                    name = product.Name,
                                    currentStock = newStock,
                                    cost = detail.UnitCost ?? product.ImportPrice ?? 100000,
                                    qty = remainingQty
                                });
                            }
                        }
                    }
                }

                await _context.SaveChangesAsync();
                return Json(new { 
                    success = true, 
                    message = "Phê duyệt và nhập kho thành công! Số lượng tồn kho đã được cập nhật.",
                    remainingItems = remainingItems
                });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = "Có lỗi xảy ra khi phê duyệt: " + ex.Message });
            }
        }

        public async Task<IActionResult> ShowProductById()
        {
            return View();
        }
    }
}
