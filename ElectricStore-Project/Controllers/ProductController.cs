using ElectricStore_Project.Services.Products;
using ElectricStore_Project.DTOs.Products;
using Microsoft.AspNetCore.Mvc;
using ElectricStore_Project.Models;
using Microsoft.EntityFrameworkCore;

namespace ElectricStore_Project.Controllers
{
    public class ProductController : Controller
    {
        private readonly IProductService productService;
        private readonly ElectronicStoreContext _context;

        public ProductController(IProductService productService, ElectronicStoreContext context)
        {
            this.productService = productService;
            this._context = context;
        }

        public async Task<IActionResult> Search(string? keyword)
        {
            if (keyword == null)
            {
                return View(new List<ProductDisplayDTO>());
            }

            ViewData["SearchQuery"] = keyword;
            var searchResults = await productService.GetAllProductByKeywordAsync(keyword);
            return View(searchResults);
        }

        public async Task<IActionResult> Filter(int categoryId)
        {

            if (categoryId <= 0)
            {
                return View(new List<ProductDisplayDTO>());
            }

            var products = await productService.GetProductsByCategoryIdAsync(categoryId);

            // Fetch the brands related to the products in this category from the database context
            var brandIds = await _context.Products
                .Where(p => p.CategoryId == categoryId && p.BrandId != null)
                .Select(p => p.BrandId)
                .Distinct()
                .ToListAsync();

            var brands = await _context.Brands
                .Where(b => brandIds.Contains(b.Id))
                .ToListAsync();

            ViewBag.Brands = brands;

            return View(products);
        }

        public async Task<IActionResult> Details(int id)
        {
            var p = await productService.GetProductByIdAsync(id);
            if (p == null)
            {
                return NotFound();
            }

            var dto = new ProductDisplayDTO
            {
                Id = p.Id,
                Name = p.Name ?? "",
                Brand = p.Brand != null ? p.Brand.BrandName ?? "No Brand" : "No Brand",
                Category = p.Category != null ? p.Category.Name ?? "No Category" : "No Category",
                SalePrice = p.SalePrice ?? 0,
                OriginalPrice = p.OriginalPrice ?? 0,
                StockQuantity = p.StockQuantity ?? 0,
                SupplierName = p.Supplier != null ? p.Supplier.Name ?? "No Supplier" : "No Supplier",
                MadeIn = p.MadeInNavigation != null ? p.MadeInNavigation.Country1 ?? "Unknown" : "Unknown",
                SalceCount = p.SaleCount.HasValue ? p.SaleCount.Value.ToString() : "0",
                Rating = p.Rating ?? 0,
                GiftInfo = p.Gift ?? "",
                IstallmentTag = p.InstallmentTag ?? "",
                Description = p.Description ?? "",
                IsActive = p.IsActive ?? false,
                ImageList = p.ProductImages.OrderBy(pi => pi.DisplayOrder).Select(pi => pi.Img ?? "").ToList()
            };

            // Fetch specifications from ProductSpecificationMapping
            dto.Specifications = await _context.ProductSpecificationMappings
                .Include(m => m.Attribute)
                .Where(m => m.ProductId == id)
                .Select(m => new ProductSpecificationDTO
                {
                    AttributeName = m.Attribute != null ? m.Attribute.Name ?? "" : "",
                    Value = m.Value ?? ""
                })
                .ToListAsync();

            // Fetch comments
            dto.Comments = await _context.Comments
                .Include(c => c.User)
                .Where(c => c.ProductId == id)
                .OrderByDescending(c => c.CreateAt)
                .Select(c => new ProductCommentDTO
                {
                    UserName = c.User != null ? (c.User.FullName ?? "Người dùng") : "Người dùng ẩn danh",
                    Content = c.Content ?? "",
                    Rating = c.Rating ?? 5.0m,
                    CreateAt = c.CreateAt ?? DateTime.Now
                })
                .ToListAsync();

            return View(dto);
        }

        [HttpPost]
        public async Task<IActionResult> AddComment(int productId, string content, decimal rating)
        {
            var userIdStr = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(userIdStr))
            {
                return Json(new { success = false, message = "Vui lòng đăng nhập để gửi bình luận!" });
            }
            int userId = int.Parse(userIdStr);

            if (rating < 1 || rating > 5)
            {
                return Json(new { success = false, message = "Đánh giá sao không hợp lệ!" });
            }

            var comment = new Comment
            {
                ProductId = productId,
                UserId = userId,
                Content = content,
                Rating = rating,
                CreateAt = DateTime.Now
            };

            _context.Comments.Add(comment);

            // Update average product rating
            var product = await _context.Products.FindAsync(productId);
            if (product != null)
            {
                var currentComments = await _context.Comments.Where(c => c.ProductId == productId).ToListAsync();
                currentComments.Add(comment);
                decimal avgRating = currentComments.Average(c => c.Rating ?? 5.0m);
                product.Rating = avgRating;
            }

            await _context.SaveChangesAsync();

            return Json(new { success = true, message = "Gửi bình luận thành công!" });
        }
    }
}
