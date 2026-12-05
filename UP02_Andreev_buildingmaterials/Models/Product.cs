using System;
using System.IO;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace UP02_Andreev_buildingmaterials
{
    public class Product
    {
        public int ProductId { get; set; }
        public string Article { get; set; }
        public string ProductName { get; set; }
        public string CategoryName { get; set; }
        public string ProductDescription { get; set; }
        public string ManufacturerName { get; set; }
        public string SupplierName { get; set; }
        public decimal Price { get; set; }
        public string UnitName { get; set; }
        public int StockQuantity { get; set; }
        public decimal DiscountPercent { get; set; }
        public string ImagePath { get; set; }
        public ImageSource ProductImage { get; set; }

        public decimal FinalPrice
        {
            get { return Math.Round(Price * (100m - DiscountPercent) / 100m, 2); }
        }

        public bool IsDiscounted
        {
            get { return DiscountPercent > 0; }
        }

        public bool IsHighDiscount
        {
            get { return DiscountPercent > 12m; }
        }

        public bool IsOutOfStock
        {
            get { return StockQuantity <= 0; }
        }

        public static ImageSource LoadProductImage(string storedPath)
        {
            string imagesFolder = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Images");
            string fileName = string.IsNullOrWhiteSpace(storedPath)
                ? "picture.png"
                : Path.GetFileName(storedPath.Replace('/', '\\'));

            string fullPath = Path.Combine(imagesFolder, fileName);
            if (!File.Exists(fullPath))
            {
                fullPath = Path.Combine(imagesFolder, "picture.png");
            }

            BitmapImage image = new BitmapImage();
            image.BeginInit();
            image.UriSource = new Uri(fullPath, UriKind.Absolute);
            image.CacheOption = BitmapCacheOption.OnLoad;
            image.EndInit();
            image.Freeze();
            return image;
        }
    }
}
