using Microsoft.Win32;
using System;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace UP02_Andreev_buildingmaterials
{
    /// <summary>
    /// Предназначено для добавления, редактирования и удаления товара каталога.
    /// </summary>
    public partial class ProductEditWindow : Window
    {
        private readonly int? _productId;
        private string _oldImagePath;
        private string _selectedImageFile;

        /// <summary>
        /// Создаёт форму добавления нового товара или редактирования существующего товара.
        /// </summary>
        /// <param name="productId">Идентификатор редактируемого товара; null означает создание новой записи.</param>
        public ProductEditWindow(int? productId)
        {
            InitializeComponent();
            _productId = productId;

            LoadDirectoryLists();

            if (_productId.HasValue)
            {
                LoadProduct();
            }
            else
            {
                WindowTitleText.Text = "Добавление товара";
                ProductImagePreview.Source = Product.LoadProductImage(null);
                DeleteProductButton.Visibility = Visibility.Collapsed;
                ProductIdTextBox.Text = "Автоматически";
                DiscountTextBox.Text = "0";
                StockTextBox.Text = "0";
            }
        }

        /// <summary>
        /// Заполняет выпадающие списки категориями, производителями, поставщиками и единицами измерения из базы данных.
        /// </summary>
        private void LoadDirectoryLists()
        {
            CategoryComboBox.ItemsSource = Core.Context.Categories
                .OrderBy(item => item.CategoryName).ToList();
            CategoryComboBox.DisplayMemberPath = "CategoryName";
            CategoryComboBox.SelectedValuePath = "CategoryId";

            ManufacturerComboBox.ItemsSource = Core.Context.Manufacturers
                .OrderBy(item => item.ManufacturerName).ToList();
            ManufacturerComboBox.DisplayMemberPath = "ManufacturerName";
            ManufacturerComboBox.SelectedValuePath = "ManufacturerId";

            SupplierComboBox.ItemsSource = Core.Context.Suppliers
                .OrderBy(item => item.SupplierName).ToList();
            SupplierComboBox.DisplayMemberPath = "SupplierName";
            SupplierComboBox.SelectedValuePath = "SupplierId";

            UnitComboBox.ItemsSource = Core.Context.Units
                .OrderBy(item => item.UnitName).ToList();
            UnitComboBox.DisplayMemberPath = "UnitName";
            UnitComboBox.SelectedValuePath = "UnitId";
        }

        /// <summary>
        /// Загружает существующий товар и устанавливает его значения в поля формы.
        /// </summary>
        private void LoadProduct()
        {
            try
            {
                var product = Core.Context.Products.FirstOrDefault(item => item.ProductId == _productId.Value);
                if (product == null)
                {
                    MessageBox.Show("Выбранный товар не найден в базе данных.", "Товар не найден",
                        MessageBoxButton.OK, MessageBoxImage.Warning);
                    DialogResult = false;
                    Close();
                    return;
                }

                WindowTitleText.Text = "Редактирование товара";
                ProductIdTextBox.Text = product.ProductId.ToString();
                ArticleTextBox.Text = product.Article;
                ProductNameTextBox.Text = product.ProductName;
                DescriptionTextBox.Text = product.ProductDescription;
                CategoryComboBox.SelectedValue = product.CategoryId;
                ManufacturerComboBox.SelectedValue = product.ManufacturerId;
                SupplierComboBox.SelectedValue = product.SupplierId;
                UnitComboBox.SelectedValue = product.UnitId;
                PriceTextBox.Text = product.Price.ToString("0.00", CultureInfo.CurrentCulture);
                StockTextBox.Text = product.StockQuantity.ToString();
                DiscountTextBox.Text = product.DiscountPercent.ToString("0.##", CultureInfo.CurrentCulture);
                _oldImagePath = product.ImagePath;
                ProductImagePreview.Source = Product.LoadProductImage(_oldImagePath);
                DeleteProductButton.Visibility = Visibility.Visible;
                IdHintText.Text = "ID доступен только для чтения.";
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить данные товара.\n\n" + ex.Message,
                    "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
                DialogResult = false;
                Close();
            }
        }

        /// <summary>
        /// Открывает диалог выбора изображения товара и обновляет предварительный просмотр.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void SelectImageButton_Click(object sender, RoutedEventArgs e)
        {
            OpenFileDialog dialog = new OpenFileDialog
            {
                Title = "Выберите фотографию строительного материала",
                Filter = "Изображения (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*.bmp",
                Multiselect = false
            };

            if (dialog.ShowDialog() != true)
            {
                return;
            }

            try
            {
                BitmapImage image = new BitmapImage();
                image.BeginInit();
                image.UriSource = new Uri(dialog.FileName, UriKind.Absolute);
                image.CacheOption = BitmapCacheOption.OnLoad;
                image.EndInit();
                image.Freeze();

                ProductImagePreview.Source = image;
                _selectedImageFile = dialog.FileName;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось открыть выбранное изображение.\n\n" + ex.Message,
                    "Ошибка изображения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        /// <summary>
        /// Проверяет заполнение полей и сохраняет новый товар либо изменения существующей записи в базе данных.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            string article = ArticleTextBox.Text.Trim();
            string productName = ProductNameTextBox.Text.Trim();
            string priceText = PriceTextBox.Text.Trim().Replace(',', '.');
            string discountText = DiscountTextBox.Text.Trim().Replace(',', '.');
            string stockText = StockTextBox.Text.Trim();

            decimal price;
            decimal discount;
            int stock;

            if (string.IsNullOrWhiteSpace(article) || string.IsNullOrWhiteSpace(productName))
            {
                ShowValidation("Заполните артикул и наименование товара.");
                return;
            }

            if (CategoryComboBox.SelectedValue == null || ManufacturerComboBox.SelectedValue == null ||
                SupplierComboBox.SelectedValue == null || UnitComboBox.SelectedValue == null)
            {
                ShowValidation("Выберите категорию, производителя, поставщика и единицу измерения.");
                return;
            }

            if (!decimal.TryParse(priceText, NumberStyles.Number, CultureInfo.InvariantCulture, out price) || price < 0)
            {
                ShowValidation("Цена должна быть числом не меньше нуля. Можно использовать дробную часть, например 12500,50.");
                return;
            }

            if (!int.TryParse(stockText, out stock) || stock < 0)
            {
                ShowValidation("Количество на складе должно быть целым числом не меньше нуля.");
                return;
            }

            if (!decimal.TryParse(discountText, NumberStyles.Number, CultureInfo.InvariantCulture, out discount) ||
                discount < 0 || discount > 100)
            {
                ShowValidation("Скидка должна быть числом от 0 до 100.");
                return;
            }

            try
            {
                bool articleExists = Core.Context.Products.Any(item =>
                    item.Article == article && (!_productId.HasValue || item.ProductId != _productId.Value));
                if (articleExists)
                {
                    ShowValidation("Товар с таким артикулом уже существует. Укажите уникальный артикул.");
                    return;
                }

                string newImagePath = _oldImagePath;
                if (!string.IsNullOrWhiteSpace(_selectedImageFile))
                {
                    newImagePath = SaveImageToApplicationFolder(_selectedImageFile);
                }

                try
                {
                    if (_productId.HasValue)
                    {
                        var product = Core.Context.Products.First(item => item.ProductId == _productId.Value);
                        product.Article = article;
                        product.ProductName = productName;
                        product.CategoryId = Convert.ToInt32(CategoryComboBox.SelectedValue);
                        product.ManufacturerId = Convert.ToInt32(ManufacturerComboBox.SelectedValue);
                        product.SupplierId = Convert.ToInt32(SupplierComboBox.SelectedValue);
                        product.UnitId = Convert.ToInt32(UnitComboBox.SelectedValue);
                        product.ProductDescription = DescriptionTextBox.Text.Trim();
                        product.Price = price;
                        product.StockQuantity = stock;
                        product.DiscountPercent = discount;
                        product.ImagePath = newImagePath;
                    }
                    else
                    {
                        var product = Core.Context.Products.Create();
                        product.Article = article;
                        product.ProductName = productName;
                        product.CategoryId = Convert.ToInt32(CategoryComboBox.SelectedValue);
                        product.ManufacturerId = Convert.ToInt32(ManufacturerComboBox.SelectedValue);
                        product.SupplierId = Convert.ToInt32(SupplierComboBox.SelectedValue);
                        product.UnitId = Convert.ToInt32(UnitComboBox.SelectedValue);
                        product.ProductDescription = DescriptionTextBox.Text.Trim();
                        product.Price = price;
                        product.StockQuantity = stock;
                        product.DiscountPercent = discount;
                        product.ImagePath = newImagePath;
                        Core.Context.Products.Add(product);
                    }

                    Core.Context.SaveChanges();

                    if (!string.IsNullOrWhiteSpace(_selectedImageFile))
                    {
                        DeleteOldImage(_oldImagePath, newImagePath);
                    }

                    MessageBox.Show(_productId.HasValue ? "Изменения товара сохранены." : "Товар добавлен.",
                        "Готово", MessageBoxButton.OK, MessageBoxImage.Information);
                    DialogResult = true;
                }
                catch
                {
                    if (!string.IsNullOrWhiteSpace(_selectedImageFile) &&
                        !string.IsNullOrWhiteSpace(newImagePath))
                    {
                        DeleteOldImage(newImagePath, _oldImagePath);
                    }
                    throw;
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось сохранить товар. Проверьте введённые данные.\n\n" + ex.Message,
                    "Ошибка сохранения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        /// <summary>
        /// Копирует выбранное изображение в папку Images приложения и возвращает имя сохранённого файла.
        /// </summary>
        /// <param name="sourcePath">Полный путь к выбранному исходному файлу.</param>
        /// <returns>Относительный путь к изображению в папке Images.</returns>
        private string SaveImageToApplicationFolder(string sourcePath)
        {
            string imagesFolder = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Images");
            Directory.CreateDirectory(imagesFolder);

            BitmapFrame source = BitmapFrame.Create(new Uri(sourcePath, UriKind.Absolute),
                BitmapCreateOptions.PreservePixelFormat, BitmapCacheOption.OnLoad);
            double scale = Math.Min(300.0 / source.PixelWidth, 200.0 / source.PixelHeight);
            if (scale > 1.0)
            {
                scale = 1.0;
            }

            TransformedBitmap resized = new TransformedBitmap(source, new ScaleTransform(scale, scale));
            PngBitmapEncoder encoder = new PngBitmapEncoder();
            encoder.Frames.Add(BitmapFrame.Create(resized));

            string fileName = "product_" + Guid.NewGuid().ToString("N") + ".png";
            string fullPath = Path.Combine(imagesFolder, fileName);
            using (FileStream stream = new FileStream(fullPath, FileMode.CreateNew, FileAccess.Write))
            {
                encoder.Save(stream);
            }

            return "Images/" + fileName;
        }

        /// <summary>
        /// Удаляет старое пользовательское изображение, если оно отличается от сохраняемого и не является изображением-заглушкой.
        /// </summary>
        /// <param name="imagePath">Путь к ранее сохранённому изображению.</param>
        /// <param name="keepImagePath">Имя изображения, которое необходимо оставить.</param>
        private void DeleteOldImage(string imagePath, string keepImagePath)
        {
            if (string.IsNullOrWhiteSpace(imagePath) || imagePath == keepImagePath)
            {
                return;
            }

            string fileName = Path.GetFileName(imagePath.Replace('/', '\\'));
            if (string.IsNullOrWhiteSpace(fileName) || fileName.Equals("picture.png", StringComparison.OrdinalIgnoreCase))
            {
                return;
            }

            string imagesFolder = Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Images"));
            string fullPath = Path.GetFullPath(Path.Combine(imagesFolder, fileName));
            if (fullPath.StartsWith(imagesFolder + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase) &&
                File.Exists(fullPath))
            {
                File.Delete(fullPath);
            }
        }

        /// <summary>
        /// Удаляет товар после подтверждения и предварительной проверки связей с заказами.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void DeleteProductButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_productId.HasValue)
            {
                return;
            }

            var product = Core.Context.Products.FirstOrDefault(item => item.ProductId == _productId.Value);
            if (product == null)
            {
                MessageBox.Show("Товар уже отсутствует в базе данных.", "Товар не найден",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                DialogResult = true;
                return;
            }

            if (Core.Context.OrderItems.Any(item => item.ProductId == product.ProductId))
            {
                MessageBox.Show("Нельзя удалить этот товар: он присутствует в одном или нескольких заказах.",
                    "Удаление запрещено", MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            MessageBoxResult answer = MessageBox.Show(
                "Удалить товар «" + product.ProductName + "»? Это действие нельзя отменить.",
                "Подтверждение удаления", MessageBoxButton.YesNo, MessageBoxImage.Warning);
            if (answer != MessageBoxResult.Yes)
            {
                return;
            }

            try
            {
                string imagePath = product.ImagePath;
                Core.Context.Products.Remove(product);
                Core.Context.SaveChanges();
                DeleteOldImage(imagePath, null);
                MessageBox.Show("Товар удалён.", "Готово", MessageBoxButton.OK, MessageBoxImage.Information);
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось удалить товар.\n\n" + ex.Message,
                    "Ошибка удаления", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        /// <summary>
        /// Отображает предупреждение о некорректных или незаполненных данных формы.
        /// </summary>
        /// <param name="message">Текст сообщения с описанием ошибки или необходимого исправления.</param>
        private void ShowValidation(string message)
        {
            MessageBox.Show(message, "Проверьте данные", MessageBoxButton.OK, MessageBoxImage.Warning);
        }

        /// <summary>
        /// Закрывает форму редактирования без сохранения несохранённых изменений.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void CancelButton_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}
