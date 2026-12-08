using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Data;
using System.Windows.Input;

namespace UP02_Andreev_buildingmaterials
{
    /// <summary>
    /// Отображает каталог товаров и обрабатывает поиск, фильтрацию, сортировку и переходы по разделам.
    /// </summary>
    public partial class CatalogWindow : Window
    {
        private readonly UserSession _session;
        private List<Product> _allProducts;
        private ICollectionView _productsView;
        private string _searchText = string.Empty;
        private string _selectedManufacturer = "Все производители";

        /// <summary>
        /// Создаёт окно каталога и настраивает элементы интерфейса в соответствии с ролью пользователя.
        /// </summary>
        /// <param name="session">Текущая пользовательская сессия.</param>
        public CatalogWindow(UserSession session)
        {
            InitializeComponent();
            _session = session;
            UserNameText.Text = session.FullName;
            UserRoleText.Text = session.RoleName;

            ToolsPanel.Visibility = session.CanUseCatalogTools
                ? Visibility.Visible
                : Visibility.Collapsed;
            OrdersButton.Visibility = session.CanViewOrders
                ? Visibility.Visible
                : Visibility.Collapsed;
            AddProductButton.Visibility = session.CanEditProducts
                ? Visibility.Visible
                : Visibility.Collapsed;
            AdminHintText.Visibility = session.CanEditProducts
                ? Visibility.Visible
                : Visibility.Collapsed;

            LoadProducts();
        }

        /// <summary>
        /// Загружает товары из базы данных и подготавливает данные и изображения для отображения в каталоге.
        /// </summary>
        private void LoadProducts()
        {
            try
            {
                string previousManufacturer = ManufacturerComboBox.SelectedItem as string;
                if (!string.IsNullOrWhiteSpace(previousManufacturer))
                {
                    _selectedManufacturer = previousManufacturer;
                }

                _allProducts = (from product in Core.Context.Products
                                join category in Core.Context.Categories
                                    on product.CategoryId equals category.CategoryId
                                join manufacturer in Core.Context.Manufacturers
                                    on product.ManufacturerId equals manufacturer.ManufacturerId
                                join supplier in Core.Context.Suppliers
                                    on product.SupplierId equals supplier.SupplierId
                                join unit in Core.Context.Units
                                    on product.UnitId equals unit.UnitId
                                orderby product.ProductName
                                select new Product
                                {
                                    ProductId = product.ProductId,
                                    Article = product.Article,
                                    ProductName = product.ProductName,
                                    CategoryName = category.CategoryName,
                                    ProductDescription = product.ProductDescription,
                                    ManufacturerName = manufacturer.ManufacturerName,
                                    SupplierName = supplier.SupplierName,
                                    Price = product.Price,
                                    UnitName = unit.UnitName,
                                    StockQuantity = product.StockQuantity,
                                    DiscountPercent = product.DiscountPercent,
                                    ImagePath = product.ImagePath
                                }).ToList();

                foreach (Product product in _allProducts)
                {
                    product.ProductImage = Product.LoadProductImage(product.ImagePath);
                }

                List<string> manufacturers = new List<string> { "Все производители" };
                manufacturers.AddRange(_allProducts.Select(item => item.ManufacturerName)
                    .Where(item => !string.IsNullOrWhiteSpace(item))
                    .Distinct(StringComparer.CurrentCultureIgnoreCase)
                    .OrderBy(item => item, StringComparer.CurrentCultureIgnoreCase));
                ManufacturerComboBox.ItemsSource = manufacturers;
                ManufacturerComboBox.SelectedItem = manufacturers.Contains(_selectedManufacturer)
                    ? _selectedManufacturer
                    : "Все производители";
                _selectedManufacturer = ManufacturerComboBox.SelectedItem as string ?? "Все производители";
                _searchText = SearchTextBox.Text.Trim();

                _productsView = CollectionViewSource.GetDefaultView(_allProducts);
                _productsView.Filter = ProductFilter;
                ApplyCurrentSort();
                ProductsItemsControl.ItemsSource = _productsView;
                ApplyCurrentFilters();
            }
            catch (Exception ex)
            {
                MessageBox.Show(
                    "Не удалось загрузить товары из базы данных.\n\n" + ex.Message +
                    "\n\nПроверьте подключение ADO.NET EDM и выполнение скрипта BD\\UP02_Andreev_BuildingMaterialsDB.sql.",
                    "Ошибка загрузки каталога",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);

                _allProducts = new List<Product>();
                ProductsItemsControl.ItemsSource = _allProducts;
                EmptyStatePanel.Visibility = Visibility.Visible;
            }
        }

        /// <summary>
        /// Проверяет, соответствует ли товар текущему текстовому запросу и выбранному фильтру каталога.
        /// </summary>
        /// <param name="item">Элемент, переданный представлением коллекции.</param>
        /// <returns>true, если товар должен отображаться в каталоге; иначе false.</returns>
        private bool ProductFilter(object item)
        {
            Product product = item as Product;
            if (product == null)
            {
                return false;
            }

            if (!string.IsNullOrWhiteSpace(_selectedManufacturer) &&
                _selectedManufacturer != "Все производители" &&
                !string.Equals(product.ManufacturerName, _selectedManufacturer, StringComparison.CurrentCultureIgnoreCase))
            {
                return false;
            }

            if (string.IsNullOrWhiteSpace(_searchText))
            {
                return true;
            }

            return ContainsText(product.Article) ||
                   ContainsText(product.ProductName) ||
                   ContainsText(product.CategoryName) ||
                   ContainsText(product.ProductDescription) ||
                   ContainsText(product.ManufacturerName) ||
                   ContainsText(product.SupplierName) ||
                   ContainsText(product.UnitName) ||
                   ContainsText(product.ImagePath);
        }

        /// <summary>
        /// Проверяет, содержит ли переданное значение текущий поисковый запрос без учёта регистра.
        /// </summary>
        /// <param name="value">Строковое значение поля товара.</param>
        /// <returns>true, если значение соответствует поисковому запросу.</returns>
        private bool ContainsText(string value)
        {
            return !string.IsNullOrEmpty(value) &&
                   value.IndexOf(_searchText, StringComparison.CurrentCultureIgnoreCase) >= 0;
        }


        /// <summary>
        /// Обновляет представление каталога с учётом текущего поискового запроса и выбранного фильтра.
        /// </summary>
        private void ApplyCurrentFilters()
        {
            if (_productsView == null)
            {
                return;
            }

            _productsView.Refresh();
            UpdateProductsCount();
        }

        /// <summary>
        /// Обновляет счётчик товаров и видимость сообщения об отсутствии результатов.
        /// </summary>
        private void UpdateProductsCount()
        {
            int count = _productsView == null ? 0 : _productsView.Cast<object>().Count();
            ProductsCountText.Text = "Найдено: " + count;
            EmptyStatePanel.Visibility = count == 0 ? Visibility.Visible : Visibility.Collapsed;
        }

        /// <summary>
        /// Обрабатывает изменение поискового запроса и обновляет список товаров.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события изменения текста.</param>
        private void SearchTextBox_TextChanged(object sender, System.Windows.Controls.TextChangedEventArgs e)
        {
            _searchText = SearchTextBox.Text.Trim();
            ApplyCurrentFilters();
        }

        /// <summary>
        /// Обрабатывает изменение фильтра по производителю.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события изменения выбранного элемента.</param>
        private void ManufacturerComboBox_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
        {
            _selectedManufacturer = ManufacturerComboBox.SelectedItem as string ?? "Все производители";
            ApplyCurrentFilters();
        }


        /// <summary>
        /// Применяет выбранный порядок сортировки к текущему представлению каталога.
        /// </summary>
        private void ApplyCurrentSort()
        {
            if (_productsView == null || SortComboBox == null)
            {
                return;
            }

            _productsView.SortDescriptions.Clear();

            switch (SortComboBox.SelectedIndex)
            {
                case 1:
                    _productsView.SortDescriptions.Add(new SortDescription("StockQuantity", ListSortDirection.Ascending));
                    break;
                case 2:
                    _productsView.SortDescriptions.Add(new SortDescription("StockQuantity", ListSortDirection.Descending));
                    break;
                case 3:
                    _productsView.SortDescriptions.Add(new SortDescription("Price", ListSortDirection.Ascending));
                    break;
                case 4:
                    _productsView.SortDescriptions.Add(new SortDescription("Price", ListSortDirection.Descending));
                    break;
                case 5:
                    _productsView.SortDescriptions.Add(new SortDescription("DiscountPercent", ListSortDirection.Ascending));
                    break;
                case 6:
                    _productsView.SortDescriptions.Add(new SortDescription("DiscountPercent", ListSortDirection.Descending));
                    break;
            }
        }

        /// <summary>
        /// Обрабатывает изменение способа сортировки каталога.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события изменения выбранного элемента.</param>
        private void SortComboBox_SelectionChanged(object sender, System.Windows.Controls.SelectionChangedEventArgs e)
        {
            ApplyCurrentSort();
            ApplyCurrentFilters();
        }

        private bool _productEditorIsOpen;

        /// <summary>
        /// Открывает форму добавления нового товара для пользователя с правами администратора.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void AddProductButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_session.IsAdministrator)
            {
                return;
            }

            OpenProductEditor(null);
        }

        /// <summary>
        /// Обрабатывает выбор карточки товара и открывает редактирование при наличии соответствующих прав.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия левой кнопки мыши.</param>
        private void ProductCard_MouseLeftButtonUp(object sender, MouseButtonEventArgs e)
        {
            if (!_session.IsAdministrator)
            {
                return;
            }

            FrameworkElement card = sender as FrameworkElement;
            Product product = card == null ? null : card.DataContext as Product;
            if (product == null)
            {
                return;
            }

            e.Handled = true;
            OpenProductEditor(product.ProductId);
        }

        /// <summary>
        /// Открывает форму добавления или редактирования товара и обновляет каталог после её закрытия.
        /// </summary>
        /// <param name="productId">Идентификатор редактируемого товара; null означает добавление нового товара.</param>
        private void OpenProductEditor(int? productId)
        {
            if (_productEditorIsOpen)
            {
                return;
            }

            _productEditorIsOpen = true;
            try
            {
                ProductEditWindow editor = new ProductEditWindow(productId);
                editor.Owner = this;
                bool? result = editor.ShowDialog();
                if (result == true)
                {
                    LoadProducts();
                }
            }
            finally
            {
                _productEditorIsOpen = false;
            }
        }

        /// <summary>
        /// Открывает список заказов для менеджера или администратора.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void OrdersButton_Click(object sender, RoutedEventArgs e)
        {
            if (!_session.CanViewOrders)
            {
                return;
            }

            OrdersWindow ordersWindow = new OrdersWindow(_session);
            ordersWindow.Owner = this;
            ordersWindow.ShowDialog();
        }

        /// <summary>
        /// Завершает текущую пользовательскую сессию и возвращает окно авторизации.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void LogoutButton_Click(object sender, RoutedEventArgs e)
        {
            LoginWindow loginWindow = new LoginWindow();
            Application.Current.MainWindow = loginWindow;
            loginWindow.Show();
            Close();
        }
    }
}
