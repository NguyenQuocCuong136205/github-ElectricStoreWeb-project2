using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;
using ElectricStore_Project.Models;

namespace ElectricStore_Project.Repositories.Orders
{
    public class OrderRepository : IOrderRepository
    {
        private readonly ElectronicStoreContext _context;

        public OrderRepository(ElectronicStoreContext context)
        {
            _context = context;
        }

        public async Task<IEnumerable<Order>> GetAllOrdersAsync()
        {
            return await _context.Orders
                .Include(o => o.User)
                .Include(o => o.Address)
                .Include(o => o.Promotion)
                .Include(o => o.StatusNavigation)
                .Include(o => o.PaymentMethodNavigation)
                .Include(o => o.PaymentStatusNavigation)
                .Include(o => o.OrderDetails)
                    .ThenInclude(od => od.Product!)
                        .ThenInclude(p => p.ProductImages)
                .OrderByDescending(o => o.CreateAt)
                .ToListAsync();
        }

        public async Task<Order?> GetOrderByIdAsync(int id)
        {
            return await _context.Orders
                .Include(o => o.User)
                .Include(o => o.Address)
                .Include(o => o.Promotion)
                .Include(o => o.StatusNavigation)
                .Include(o => o.PaymentMethodNavigation)
                .Include(o => o.PaymentStatusNavigation)
                .Include(o => o.OrderDetails)
                    .ThenInclude(od => od.Product!)
                        .ThenInclude(p => p.ProductImages)
                .FirstOrDefaultAsync(o => o.Id == id);
        }

        // index
        public async Task<IEnumerable<Order>> GetOrdersByUserIdAsync(int userId)
        {
            return await _context.Orders
                .Include(o => o.Address)
                .Include(o => o.Promotion)
                .Include(o => o.StatusNavigation)
                .Include(o => o.PaymentMethodNavigation)
                .Include(o => o.PaymentStatusNavigation)
                .Include(o => o.OrderDetails)
                    .ThenInclude(od => od.Product!)
                        .ThenInclude(p => p.ProductImages)
                .Where(o => o.UserId == userId)
                .OrderByDescending(o => o.CreateAt)
                .ToListAsync();
        }

        public async Task<bool> CreateOrderAsync(Order order)
        {
            try
            {
                await _context.Orders.AddAsync(order);
                return await _context.SaveChangesAsync() > 0;
            }
            catch
            {
                return false;
            }
        }

        public async Task<bool> UpdateOrderAsync(Order order)
        {
            try
            {
                _context.Orders.Update(order);
                return await _context.SaveChangesAsync() > 0;
            }
            catch
            {
                return false;
            }
        }

        public async Task<bool> DeleteOrderAsync(int id)
        {
            try
            {
                var order = await _context.Orders.FindAsync(id);
                if (order == null) return false;

                var details = _context.OrderDetails.Where(od => od.OrderId == id);
                _context.OrderDetails.RemoveRange(details);
                
                _context.Orders.Remove(order);
                return await _context.SaveChangesAsync() > 0;
            }
            catch
            {
                return false;
            }
        }
    }
}
