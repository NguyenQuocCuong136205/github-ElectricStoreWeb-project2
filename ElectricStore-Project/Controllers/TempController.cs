using ElectricStore_Project.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace ElectricStore_Project.Controllers
{
    public class TempController : Controller
    {
        // used to check data in database, not used as a page in project
        ElectronicStoreContext dbContext;

        public TempController(ElectronicStoreContext context)
        {
            dbContext = context;
        }

        public async Task<IActionResult> Index()
        {
            var allOrderStatuss = await dbContext.OrderStatuses.ToListAsync();
            return View(allOrderStatuss);
        }
    }
}
