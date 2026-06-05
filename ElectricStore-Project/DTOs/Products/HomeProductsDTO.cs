using System.Collections.Generic;

namespace ElectricStore_Project.DTOs.Products
{
    public class HomeProductsDTO
    {
        public List<ProductDisplayDTO> LatestProducts { get; set; } = new List<ProductDisplayDTO>();
        public List<ProductDisplayDTO> BestSellers { get; set; } = new List<ProductDisplayDTO>();
        public List<ProductDisplayDTO> TopRated { get; set; } = new List<ProductDisplayDTO>();
        public List<ProductDisplayDTO> AllProducts { get; set; } = new List<ProductDisplayDTO>();
    }
}
