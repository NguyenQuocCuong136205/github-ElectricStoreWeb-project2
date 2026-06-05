using System;
using System.Linq;
using System.Security.Claims;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ElectricStore_Project.Models;

namespace ElectricStore_Project.Controllers
{
    public class PromotionController : Controller
    {
        private readonly ElectronicStoreContext _context;

        public PromotionController(ElectronicStoreContext context)
        {
            _context = context;
        }

        // Display user's claimed promotions
        [HttpGet]
        public async Task<IActionResult> Index()
        {
            var userIdStr = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(userIdStr))
            {
                TempData["ErrorMessage"] = "Vui lòng đăng nhập để xem ví Voucher của bạn!";
                return RedirectToAction("Login", "User");
            }
            int userId = int.Parse(userIdStr);

            var userPromotions = await _context.UserPromotions
                .Include(up => up.Promotion)
                .Where(up => up.UserId == userId)
                .OrderByDescending(up => up.CreatedAt)
                .ToListAsync();

            var user = await _context.Users.FindAsync(userId);
            ViewBag.UserName = user?.FullName ?? User.Identity?.Name ?? "Khách";
            ViewBag.UserId = userId;

            return View(userPromotions);
        }

        // AJAX POST to claim/add a promotion code
        [HttpPost]
        public async Task<IActionResult> AddPromotion(string code)
        {
            var userIdStr = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(userIdStr))
            {
                return Json(new { success = false, message = "Vui lòng đăng nhập trước khi thêm mã giảm giá!" });
            }
            int userId = int.Parse(userIdStr);

            if (string.IsNullOrWhiteSpace(code))
            {
                return Json(new { success = false, message = "Vui lòng nhập mã giảm giá!" });
            }

            code = code.Trim().ToUpper();

            // 1. Check if the promotion code exists and is active
            var promotion = await _context.Promotions
                .FirstOrDefaultAsync(p => p.Code == code);

            if (promotion == null)
            {
                return Json(new { success = false, message = "Mã giảm giá này không tồn tại!" });
            }

            if (!(promotion.IsActive ?? false))
            {
                return Json(new { success = false, message = "Mã giảm giá này hiện không còn hoạt động!" });
            }

            // 2. Validate usage date
            var now = DateTime.Now;
            if (promotion.StartDate.HasValue && promotion.StartDate.Value > now)
            {
                return Json(new { success = false, message = $"Mã giảm giá chưa được áp dụng (bắt đầu từ {promotion.StartDate.Value:dd/MM/yyyy HH:mm})!" });
            }

            if (promotion.EndDate.HasValue && promotion.EndDate.Value < now)
            {
                return Json(new { success = false, message = "Mã giảm giá này đã hết hạn sử dụng!" });
            }

            // 3. Validate usage limit
            if (promotion.UsageLimit.HasValue && promotion.UsedCount.HasValue && promotion.UsedCount.Value >= promotion.UsageLimit.Value)
            {
                return Json(new { success = false, message = "Mã giảm giá này đã đạt giới hạn lượt sử dụng tối đa!" });
            }

            // 4. Check if user already added this promotion
            var alreadyClaimed = await _context.UserPromotions
                .AnyAsync(up => up.UserId == userId && up.PromotionId == promotion.Id);

            if (alreadyClaimed)
            {
                return Json(new { success = false, message = "Bạn đã lưu mã giảm giá này trong tài khoản rồi!" });
            }

            // 5. Save the claimed promotion to database
            var userPromotion = new UserPromotion
            {
                UserId = userId,
                PromotionId = promotion.Id,
                IsUsed = false,
                CreatedAt = now
            };

            _context.UserPromotions.Add(userPromotion);
            await _context.SaveChangesAsync();

            return Json(new { success = true, message = "Lưu mã giảm giá thành công!" });
        }
    }
}
