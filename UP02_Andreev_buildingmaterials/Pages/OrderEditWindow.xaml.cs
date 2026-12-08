using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows;

namespace UP02_Andreev_buildingmaterials
{
    /// <summary>
    /// Предназначено для создания и редактирования заказа и его товарных позиций.
    /// </summary>
    public partial class OrderEditWindow : Window
    {
        private readonly int? _orderId;
        private string _originalOrderDateSource;

        /// <summary>
        /// Создаёт форму добавления нового заказа или редактирования существующего.
        /// </summary>
        /// <param name="orderId">Идентификатор редактируемого заказа; null означает создание нового заказа.</param>
        public OrderEditWindow(int? orderId)
        {
            InitializeComponent();
            _orderId = orderId;
            LoadDirectories();

            if (_orderId.HasValue)
            {
                LoadOrder();
            }
            else
            {
                WindowTitleText.Text = "Добавление заказа";
                int nextNumber = (Core.Context.Orders
                    .Select(item => (int?)item.SourceOrderNumber).Max() ?? 0) + 1;
                OrderNumberTextBox.Text = nextNumber.ToString();
                OrderDatePicker.SelectedDate = DateTime.Today;
                DeliveryDatePicker.SelectedDate = DateTime.Today.AddDays(1);
                PickupCodeTextBox.Text = string.Empty;
            }
        }

        /// <summary>
        /// Заполняет выпадающие списки покупателями, статусами и пунктами выдачи.
        /// </summary>
        private void LoadDirectories()
        {
            CustomerComboBox.ItemsSource = Core.Context.Customers
                .OrderBy(item => item.FullName).ToList();
            CustomerComboBox.DisplayMemberPath = "FullName";
            CustomerComboBox.SelectedValuePath = "CustomerId";

            StatusComboBox.ItemsSource = Core.Context.OrderStatuses
                .OrderBy(item => item.StatusName).ToList();
            StatusComboBox.DisplayMemberPath = "StatusName";
            StatusComboBox.SelectedValuePath = "StatusId";

            PickupPointComboBox.ItemsSource = Core.Context.PickupPoints
                .OrderBy(item => item.PickupPointId).ToList();
            PickupPointComboBox.DisplayMemberPath = "Address";
            PickupPointComboBox.SelectedValuePath = "PickupPointId";
        }

        /// <summary>
        /// Загружает выбранный заказ и его товарные позиции в поля формы.
        /// </summary>
        private void LoadOrder()
        {
            try
            {
                var order = Core.Context.Orders.FirstOrDefault(item => item.OrderId == _orderId.Value);
                if (order == null)
                {
                    MessageBox.Show("Выбранный заказ не найден в базе данных.", "Заказ не найден",
                        MessageBoxButton.OK, MessageBoxImage.Warning);
                    DialogResult = false;
                    Close();
                    return;
                }

                WindowTitleText.Text = "Редактирование заказа";
                OrderNumberTextBox.Text = order.SourceOrderNumber.ToString();
                CustomerComboBox.SelectedValue = order.CustomerId;
                StatusComboBox.SelectedValue = order.StatusId;
                PickupPointComboBox.SelectedValue = order.PickupPointId;
                PickupCodeTextBox.Text = order.PickupCode;
                OrderDatePicker.SelectedDate = order.OrderDate;
                DeliveryDatePicker.SelectedDate = order.DeliveryDate;
                _originalOrderDateSource = order.OrderDateSource;

                if (!string.IsNullOrWhiteSpace(_originalOrderDateSource))
                {
                    SourceDateInfoText.Text = "В исходном файле указана некорректная дата: " +
                                              _originalOrderDateSource +
                                              ". Если оставить поле даты заказа пустым, исходное значение сохранится. " +
                                              "Чтобы исправить дату, выберите корректную дату в календаре.";
                    SourceDateInfoText.Visibility = Visibility.Visible;
                }

                var items = Core.Context.OrderItems
                    .Where(item => item.OrderId == order.OrderId)
                    .OrderBy(item => item.OrderItemId)
                    .Select(item => new { item.SourceArticle, item.Quantity })
                    .ToList();

                OrderItemsTextBox.Text = string.Join(Environment.NewLine,
                    items.Select(item => item.SourceArticle + "; " + item.Quantity));
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось загрузить заказ.\n\n" + ex.Message,
                    "Ошибка загрузки", MessageBoxButton.OK, MessageBoxImage.Error);
                DialogResult = false;
                Close();
            }
        }

        /// <summary>
        /// Проверяет данные формы и сохраняет новый заказ либо изменения выбранного заказа и его позиций.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void SaveButton_Click(object sender, RoutedEventArgs e)
        {
            if (CustomerComboBox.SelectedValue == null || StatusComboBox.SelectedValue == null ||
                PickupPointComboBox.SelectedValue == null)
            {
                ShowValidation("Выберите покупателя, статус и пункт выдачи.");
                return;
            }

            if (!OrderDatePicker.SelectedDate.HasValue && !_orderId.HasValue)
            {
                ShowValidation("Укажите дату заказа.");
                return;
            }

            if (!DeliveryDatePicker.SelectedDate.HasValue)
            {
                ShowValidation("Укажите дату выдачи.");
                return;
            }

            string pickupCode = PickupCodeTextBox.Text.Trim();
            if (string.IsNullOrWhiteSpace(pickupCode))
            {
                ShowValidation("Укажите код для получения заказа.");
                return;
            }

            List<Tuple<string, int>> lines;
            string parseError;
            if (!TryParseItems(OrderItemsTextBox.Text, out lines, out parseError))
            {
                ShowValidation(parseError);
                return;
            }

            try
            {
                List<Tuple<int?, string, int>> productItems = new List<Tuple<int?, string, int>>();
                foreach (Tuple<string, int> line in lines)
                {
                    var product = Core.Context.Products.FirstOrDefault(item => item.Article == line.Item1);
                    if (product == null)
                    {
                        bool isUnresolvedSourceItem = _orderId.HasValue && Core.Context.OrderItems.Any(item =>
                            item.OrderId == _orderId.Value && item.ProductId == null && item.SourceArticle == line.Item1);
                        if (!isUnresolvedSourceItem)
                        {
                            ShowValidation("Товар с артикулом «" + line.Item1 + "» не найден. Проверьте артикул.");
                            return;
                        }

                        productItems.Add(Tuple.Create((int?)null, line.Item1, line.Item2));
                    }
                    else
                    {
                        productItems.Add(Tuple.Create((int?)product.ProductId, line.Item1, line.Item2));
                    }
                }

                DateTime? orderDate = OrderDatePicker.SelectedDate;
                DateTime? deliveryDate = DeliveryDatePicker.SelectedDate;
                int customerId = Convert.ToInt32(CustomerComboBox.SelectedValue);
                int statusId = Convert.ToInt32(StatusComboBox.SelectedValue);
                int pickupPointId = Convert.ToInt32(PickupPointComboBox.SelectedValue);

                using (var transaction = Core.Context.Database.BeginTransaction())
                {
                    var order = _orderId.HasValue
                        ? Core.Context.Orders.First(item => item.OrderId == _orderId.Value)
                        : Core.Context.Orders.Create();

                    if (!_orderId.HasValue)
                    {
                        order.SourceOrderNumber = (Core.Context.Orders
                            .Select(item => (int?)item.SourceOrderNumber).Max() ?? 0) + 1;
                        Core.Context.Orders.Add(order);
                    }

                    order.CustomerId = customerId;
                    order.StatusId = statusId;
                    order.PickupPointId = pickupPointId;
                    order.PickupCode = pickupCode;
                    order.DeliveryDate = deliveryDate.Value;

                    if (orderDate.HasValue)
                    {
                        order.OrderDate = orderDate.Value;
                        order.OrderDateSource = null;
                    }
                    else if (!_orderId.HasValue)
                    {
                        order.OrderDate = null;
                        order.OrderDateSource = null;
                    }

                    Core.Context.SaveChanges();

                    if (_orderId.HasValue)
                    {
                        var oldItems = Core.Context.OrderItems
                            .Where(item => item.OrderId == order.OrderId).ToList();
                        foreach (var oldItem in oldItems)
                        {
                            Core.Context.OrderItems.Remove(oldItem);
                        }
                    }

                    foreach (Tuple<int?, string, int> item in productItems)
                    {
                        var orderItem = Core.Context.OrderItems.Create();
                        orderItem.OrderId = order.OrderId;
                        orderItem.ProductId = item.Item1;
                        orderItem.SourceArticle = item.Item2;
                        orderItem.Quantity = item.Item3;
                        Core.Context.OrderItems.Add(orderItem);
                    }

                    Core.Context.SaveChanges();
                    transaction.Commit();
                }

                MessageBox.Show(_orderId.HasValue ? "Изменения заказа сохранены." : "Заказ добавлен.",
                    "Готово", MessageBoxButton.OK, MessageBoxImage.Information);
                DialogResult = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Не удалось сохранить заказ.\n\n" + ex.Message,
                    "Ошибка сохранения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        /// <summary>
        /// Разбирает строки товарных позиций в формате «АРТИКУЛ; количество» и проверяет корректность количества.
        /// </summary>
        /// <param name="text">Текстовое содержимое поля товарных позиций.</param>
        /// <param name="lines">Список разобранных пар «артикул - количество».</param>
        /// <param name="error">Описание ошибки, если строку не удалось разобрать.</param>
        /// <returns>true, если все строки корректны; иначе false.</returns>
        private bool TryParseItems(string text, out List<Tuple<string, int>> lines, out string error)
        {
            lines = new List<Tuple<string, int>>();
            error = string.Empty;

            string[] rows = (text ?? string.Empty).Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
            if (rows.Length == 0)
            {
                error = "Добавьте хотя бы одну товарную позицию в заказ.";
                return false;
            }

            foreach (string row in rows)
            {
                string[] parts = row.Split(';');
                if (parts.Length != 2)
                {
                    error = "Неверная строка «" + row + "». Используйте формат: АРТИКУЛ; количество.";
                    return false;
                }

                string article = parts[0].Trim();
                int quantity;
                if (string.IsNullOrWhiteSpace(article) || !int.TryParse(parts[1].Trim(), out quantity) || quantity <= 0)
                {
                    error = "Проверьте артикул и количество в строке «" + row + "». Количество должно быть целым числом больше нуля.";
                    return false;
                }

                if (lines.Any(item => item.Item1.Equals(article, StringComparison.OrdinalIgnoreCase)))
                {
                    error = "Артикул «" + article + "» указан несколько раз. Объедините количество в одной строке.";
                    return false;
                }

                lines.Add(Tuple.Create(article, quantity));
            }

            return true;
        }

        /// <summary>
        /// Отображает предупреждение о некорректно заполненных данных заказа.
        /// </summary>
        /// <param name="message">Текст сообщения с описанием ошибки или необходимого исправления.</param>
        private void ShowValidation(string message)
        {
            MessageBox.Show(message, "Проверьте данные", MessageBoxButton.OK, MessageBoxImage.Warning);
        }

        /// <summary>
        /// Закрывает форму заказа без сохранения несохранённых изменений.
        /// </summary>
        /// <param name="sender">Источник события.</param>
        /// <param name="e">Аргументы события нажатия кнопки.</param>
        private void CancelButton_Click(object sender, RoutedEventArgs e)
        {
            DialogResult = false;
        }
    }
}
