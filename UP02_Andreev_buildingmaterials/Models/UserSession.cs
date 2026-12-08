namespace UP02_Andreev_buildingmaterials
{
    /// <summary>
    /// Хранит сведения о текущем пользователе, его роли и доступных действиях.
    /// </summary>
    public class UserSession
    {
        /// <summary>Получает или задаёт значение свойства: идентификатор пользователя в базе данных.</summary>
        /// <value>Идентификатор пользователя в базе данных.</value>
        public int UserId { get; set; }
        /// <summary>Получает или задаёт значение свойства: фио пользователя, отображаемое в интерфейсе.</summary>
        /// <value>ФИО пользователя, отображаемое в интерфейсе.</value>
        public string FullName { get; set; }
        /// <summary>Получает или задаёт значение свойства: наименование роли текущего пользователя.</summary>
        /// <value>Наименование роли текущего пользователя.</value>
        public string RoleName { get; set; }
        /// <summary>Получает или задаёт значение свойства: указывает, создана ли гостевая сессия.</summary>
        /// <value>Указывает, создана ли гостевая сессия.</value>
        public bool IsGuest { get; set; }

        /// <summary>Проверяет, принадлежит ли текущая сессия пользователю с ролью менеджера.</summary>
        /// <value>true, если роль пользователя - «Менеджер»; иначе false.</value>
        public bool IsManager
        {
            get { return RoleName == "Менеджер"; }
        }

        /// <summary>Проверяет, принадлежит ли текущая сессия пользователю с ролью администратора.</summary>
        /// <value>true, если роль пользователя - «Администратор»; иначе false.</value>
        public bool IsAdministrator
        {
            get { return RoleName == "Администратор"; }
        }

        /// <summary>Определяет, доступны ли пользователю инструменты каталога.</summary>
        /// <value>true для менеджера и администратора; иначе false.</value>
        public bool CanUseCatalogTools
        {
            get { return IsManager || IsAdministrator; }
        }

        /// <summary>Определяет, разрешено ли пользователю изменять товары.</summary>
        /// <value>true только для администратора; иначе false.</value>
        public bool CanEditProducts
        {
            get { return IsAdministrator; }
        }

        /// <summary>Определяет, разрешён ли пользователю просмотр заказов.</summary>
        /// <value>true для менеджера и администратора; иначе false.</value>
        public bool CanViewOrders
        {
            get { return IsManager || IsAdministrator; }
        }

        /// <summary>Определяет, разрешено ли пользователю управлять заказами.</summary>
        /// <value>true только для администратора; иначе false.</value>
        public bool CanManageOrders
        {
            get { return IsAdministrator; }
        }

        /// <summary>
        /// Создаёт гостевую сессию с ролью «Гость» без привязки к записи пользователя в базе данных.
        /// </summary>
        /// <returns>Объект гостевой сессии.</returns>
        public static UserSession CreateGuest()
        {
            return new UserSession
            {
                UserId = 0,
                FullName = "Гость",
                RoleName = "Гость",
                IsGuest = true
            };
        }
    }
}
