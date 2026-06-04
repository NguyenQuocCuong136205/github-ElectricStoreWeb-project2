using ElectricStore_Project.Models;
using ElectricStore_Project.Services.Products;
using ElectricStore_Project.DTOs.Products;
using Microsoft.AspNetCore.Mvc;
using System.Diagnostics;
using System.Linq;

namespace ElectricStore_Project.Controllers
{
    public class HomeController : Controller
    {
        IProductService productService;
        public HomeController(IProductService productService)
        {
            this.productService = productService;
        }

        public async Task<IActionResult> Index()
        {
            var products = await productService.GetProductDisplayDTOsAsync();
            var activeProducts = products.Where(p => p.IsActive).ToList();

            var homeDto = new HomeProductsDTO
            {
                LatestProducts = activeProducts.OrderByDescending(p => p.Id).Take(8).ToList(),
                BestSellers = activeProducts.OrderByDescending(p => {
                    int.TryParse(p.SalceCount, out var count);
                    return count;
                }).Take(8).ToList(),
                TopRated = activeProducts.OrderByDescending(p => p.Rating).Take(8).ToList(),
                AllProducts = activeProducts
            };

            return View(homeDto);
        }

        public IActionResult Privacy()
        {
            return View();
        }


        // sử dụng để vứt các mã lỗi và thông tin lỗi vào trang lỗi, giúp người dùng hiểu rõ hơn về lỗi đã xảy ra và có thể cung cấp thông tin hữu ích cho việc gỡ lỗi.
        [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
        public IActionResult Error()
        {
            return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
        }
    }
}
