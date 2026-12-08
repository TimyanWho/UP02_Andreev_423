namespace UP02_Andreev_buildingmaterials
{
    /// <summary>
    /// Содержит общий контекст Entity Framework 6 для доступа к базе данных приложения.
    /// </summary>
    public static class Core
    {
        /// <summary>
        /// Контекст Entity Framework 6, используемый окнами приложения для чтения и изменения данных базы.
        /// </summary>
        public static UP02_Andreev_BuildingMaterialsDBEntities Context = new UP02_Andreev_BuildingMaterialsDBEntities();
    }
}
