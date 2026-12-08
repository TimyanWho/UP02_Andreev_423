using System;

namespace UP02_Andreev_buildingmaterials
{
    /// <summary>
    /// Содержит объединённые сведения о заказе для отображения в списке заказов.
    /// </summary>
    public class OrderSummary
    {
        /// <summary>Получает или задаёт значение свойства: идентификатор заказа в базе данных.</summary>
        /// <value>Идентификатор заказа в базе данных.</value>
        public int OrderId { get; set; }
        /// <summary>Получает или задаёт значение свойства: исходный номер заказа, если он присутствует в импортированных данных.</summary>
        /// <value>Исходный номер заказа, если он присутствует в импортированных данных.</value>
        public int? SourceOrderNumber { get; set; }
        /// <summary>Получает или задаёт значение свойства: список артикулов товаров, включённых в заказ.</summary>
        /// <value>Список артикулов товаров, включённых в заказ.</value>
        public string Articles { get; set; }
        /// <summary>Получает или задаёт значение свойства: фио покупателя.</summary>
        /// <value>ФИО покупателя.</value>
        public string CustomerName { get; set; }
        /// <summary>Получает или задаёт значение свойства: дата оформления заказа, если она корректно представлена типом datetime.</summary>
        /// <value>Дата оформления заказа, если она корректно представлена типом DateTime.</value>
        public DateTime? OrderDate { get; set; }
        /// <summary>Получает или задаёт значение свойства: исходное текстовое представление даты заказа для сохранения импортированных значений.</summary>
        /// <value>Исходное текстовое представление даты заказа для сохранения импортированных значений.</value>
        public string OrderDateSource { get; set; }
        /// <summary>Получает или задаёт значение свойства: дата выдачи или доставки заказа.</summary>
        /// <value>Дата выдачи или доставки заказа.</value>
        public DateTime? DeliveryDate { get; set; }
        /// <summary>Получает или задаёт значение свойства: адрес пункта выдачи заказа.</summary>
        /// <value>Адрес пункта выдачи заказа.</value>
        public string PickupPointAddress { get; set; }
        /// <summary>Получает или задаёт значение свойства: код получения заказа.</summary>
        /// <value>Код получения заказа.</value>
        public string PickupCode { get; set; }
        /// <summary>Получает или задаёт значение свойства: наименование текущего статуса заказа.</summary>
        /// <value>Наименование текущего статуса заказа.</value>
        public string StatusName { get; set; }

        /// <summary>Подготавливает дату заказа для вывода в таблице.</summary>
        /// <value>Отформатированная дата либо исходное текстовое значение, если дата не распознана.</value>
        public string OrderDateDisplay
        {
            get
            {
                if (OrderDate.HasValue)
                {
                    return OrderDate.Value.ToString("dd.MM.yyyy");
                }

                return OrderDateSource ?? string.Empty;
            }
        }
    }
}
