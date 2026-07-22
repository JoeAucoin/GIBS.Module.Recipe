using Microsoft.EntityFrameworkCore.Migrations;
using Microsoft.EntityFrameworkCore.Migrations.Operations;
using Microsoft.EntityFrameworkCore.Migrations.Operations.Builders;
using Oqtane.Databases.Interfaces;
using Oqtane.Migrations;
using Oqtane.Migrations.EntityBuilders;

namespace GIBS.Module.Recipe.Migrations.EntityBuilders
{
    public class IngredientGroupEntityBuilder : AuditableBaseEntityBuilder<IngredientGroupEntityBuilder>
    {
        private const string _entityTableName = "GIBSRecipe_IngredientGroup";
        private readonly PrimaryKey<IngredientGroupEntityBuilder> _primaryKey = new("PK_GIBSRecipe_IngredientGroup", x => x.IngredientGroupId);
        private readonly ForeignKey<IngredientGroupEntityBuilder> _moduleForeignKey = new("FK_GIBSRecipe_IngredientGroup_Module", x => x.ModuleId, "Module", "ModuleId", ReferentialAction.NoAction);
        private readonly ForeignKey<IngredientGroupEntityBuilder> _recipeForeignKey = new("FK_GIBSRecipe_IngredientGroup_Recipe", x => x.RecipeId, "GIBSRecipe", "RecipeId", ReferentialAction.Cascade);

        public IngredientGroupEntityBuilder(MigrationBuilder migrationBuilder, IDatabase database) : base(migrationBuilder, database)
        {
            EntityTableName = _entityTableName;
            PrimaryKey = _primaryKey;
            ForeignKeys.Add(_moduleForeignKey);
            ForeignKeys.Add(_recipeForeignKey);
        }

        protected override IngredientGroupEntityBuilder BuildTable(ColumnsBuilder table)
        {
            IngredientGroupId = AddAutoIncrementColumn(table, "IngredientGroupId");
            ModuleId = AddIntegerColumn(table, "ModuleId", false);
            RecipeId = AddIntegerColumn(table, "RecipeId");
            Name = AddStringColumn(table, "Name", 255, false);
            SortOrder = AddIntegerColumn(table, "SortOrder",false, 0);
            AddAuditableColumns(table);
            return this;
        }

        public OperationBuilder<AddColumnOperation> IngredientGroupId { get; set; }
        public OperationBuilder<AddColumnOperation> ModuleId { get; set; }
        public OperationBuilder<AddColumnOperation> RecipeId { get; set; }
        public OperationBuilder<AddColumnOperation> Name { get; set; }
        public OperationBuilder<AddColumnOperation> SortOrder { get; set; }
    }
}
