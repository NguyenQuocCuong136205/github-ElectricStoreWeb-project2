using ElectricStore_Project.Models;
using Microsoft.EntityFrameworkCore;

namespace ElectricStore_Project.Repositories.Products
{
    public class ProductRepository : IProductRepository
    {
        ElectronicStoreContext _context;

        public ProductRepository(ElectronicStoreContext electronicStoreContext)
        {
            _context = electronicStoreContext;
        }
        public async Task<IEnumerable<ElectricStore_Project.Models.Product>> GetAllProductsAsync()
        {
            return await _context.Products
                .Include(p => p.Brand)
                .Include(p => p.Category)
                .Include(p => p.Supplier)
                .Include(p => p.MadeInNavigation)
                .Include(p => p.ProductImages)
                .ToListAsync();
        }

        public async Task<ElectricStore_Project.Models.Product?> GetProductByIdAsync(int id)
        {
            return await _context.Products
                .Include(p => p.Brand)
                .Include(p => p.Category)
                .Include(p => p.ProductImages)
                .Include(p => p.MadeInNavigation)
                .Include(p => p.Supplier)
                .FirstOrDefaultAsync(p => p.Id == id);
        }

        public async Task<IEnumerable<ElectricStore_Project.Models.Product>> GetAllProductByKeyworkAsync(string keywork)
        {
            return await _context.Products
                .Include(p => p.Brand)
                .Include(p => p.Category)
                .Include(p => p.Supplier)
                .Include(p => p.MadeInNavigation)
                .Include(p => p.ProductImages)
                .Where(p => p.Name != null && p.Name.Contains(keywork))
                .ToListAsync();
        }

        // index
        public async Task<IEnumerable<ElectricStore_Project.Models.Product>> GetProductsByCategoryIdAsync(int categoryId)
        {
            return await _context.Products
                .Include(p => p.Brand)
                .Include(p => p.Category)
                .Include(p => p.Supplier)
                .Include(p => p.MadeInNavigation)
                .Include(p => p.ProductImages)
                .Where(p => p.CategoryId == categoryId)
                .ToListAsync();
        }
    }
}
