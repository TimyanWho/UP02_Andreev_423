namespace UP02_Andreev_toys
{
    /// <summary>
    /// Содержит общий контекст Entity Framework 6 для доступа к базе данных приложения.
    /// </summary>
    public static class Core
    {
        /// <summary>
        /// Контекст Entity Framework 6, используемый окнами приложения для чтения и изменения данных базы.
        /// </summary>
        public static UP02_Andreev_ToysDBEntities Context = new UP02_Andreev_ToysDBEntities();
    }
}
