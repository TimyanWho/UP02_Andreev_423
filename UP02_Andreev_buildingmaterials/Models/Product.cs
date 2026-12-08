using System;
using System.IO;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace UP02_Andreev_buildingmaterials
{
    /// <summary>
    /// Представляет товар каталога и вычисляемые значения, используемые при отображении карточки товара.
    /// </summary>
    public class Product
    {
        /// <summary>Получает или задаёт значение свойства: идентификатор товара в базе данных.</summary>
        /// <value>Идентификатор товара в базе данных.</value>
        public int ProductId { get; set; }
        /// <summary>Получает или задаёт значение свойства: артикул товара.</summary>
        /// <value>Артикул товара.</value>
        public string Article { get; set; }
        /// <summary>Получает или задаёт значение свойства: наименование товара.</summary>
        /// <value>Наименование товара.</value>
        public string ProductName { get; set; }
        /// <summary>Получает или задаёт значение свойства: наименование категории товара.</summary>
        /// <value>Наименование категории товара.</value>
        public string CategoryName { get; set; }
        /// <summary>Получает или задаёт значение свойства: описание и характеристики товара.</summary>
        /// <value>Описание и характеристики товара.</value>
        public string ProductDescription { get; set; }
        /// <summary>Получает или задаёт значение свойства: наименование производителя.</summary>
        /// <value>Наименование производителя.</value>
        public string ManufacturerName { get; set; }
        /// <summary>Получает или задаёт значение свойства: наименование поставщика.</summary>
        /// <value>Наименование поставщика.</value>
        public string SupplierName { get; set; }
        /// <summary>Получает или задаёт значение свойства: цена товара до применения скидки.</summary>
        /// <value>Цена товара до применения скидки.</value>
        public decimal Price { get; set; }
        /// <summary>Получает или задаёт значение свойства: наименование единицы измерения.</summary>
        /// <value>Наименование единицы измерения.</value>
        public string UnitName { get; set; }
        /// <summary>Получает или задаёт значение свойства: количество товара на складе.</summary>
        /// <value>Количество товара на складе.</value>
        public int StockQuantity { get; set; }
        /// <summary>Получает или задаёт значение свойства: размер скидки в процентах.</summary>
        /// <value>Размер скидки в процентах.</value>
        public decimal DiscountPercent { get; set; }
        /// <summary>Получает или задаёт значение свойства: путь или имя файла изображения товара, сохранённое в базе данных.</summary>
        /// <value>Путь или имя файла изображения товара, сохранённое в базе данных.</value>
        public string ImagePath { get; set; }
        /// <summary>Получает или задаёт значение свойства: изображение товара, загруженное для отображения в wpf-интерфейсе.</summary>
        /// <value>Изображение товара, загруженное для отображения в WPF-интерфейсе.</value>
        public ImageSource ProductImage { get; set; }

        /// <summary>Рассчитывает итоговую стоимость товара после применения скидки.</summary>
        /// <value>Стоимость товара с учётом скидки, округлённая до двух знаков после запятой.</value>
        public decimal FinalPrice
        {
            get { return Math.Round(Price * (100m - DiscountPercent) / 100m, 2); }
        }

        /// <summary>Проверяет, установлена ли для товара скидка.</summary>
        /// <value>true, если размер скидки больше нуля; иначе false.</value>
        public bool IsDiscounted
        {
            get { return DiscountPercent > 0; }
        }

        /// <summary>Проверяет, превышает ли скидка установленный для предметной области порог.</summary>
        /// <value>true, если скидка превышает порог, заданный в проекте; иначе false.</value>
        public bool IsHighDiscount
        {
            get { return DiscountPercent > 12m; }
        }

        /// <summary>Проверяет, отсутствует ли товар на складе.</summary>
        /// <value>true, если количество товара на складе равно нулю или меньше; иначе false.</value>
        public bool IsOutOfStock
        {
            get { return StockQuantity <= 0; }
        }

        /// <summary>
        /// Загружает изображение товара из папки Images. Если указанного файла нет, используется изображение-заглушка.
        /// </summary>
        /// <param name="storedPath">Сохранённый в базе путь или имя файла изображения.</param>
        /// <returns>Загруженное изображение для отображения в карточке товара.</returns>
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
