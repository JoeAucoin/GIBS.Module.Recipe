using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Oqtane.Databases.Interfaces;
using Oqtane.Migrations;
using GIBS.Module.Recipe.Migrations.EntityBuilders;
using GIBS.Module.Recipe.Repository;

namespace GIBS.Module.Recipe.Migrations
{
    [DbContext(typeof(RecipeContext))]
    [Migration("GIBS.Module.Recipe.01.00.03.00")]
    public class AddIngredientGrouping_Idempotent : MultiDatabaseMigration
    {
        public AddIngredientGrouping_Idempotent(IDatabase database) : base(database)
        {
        }

        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Try with default value parameter
            // }

            // Independent Tables
            var ingredientGroupEntityBuilder = new IngredientGroupEntityBuilder(migrationBuilder, ActiveDatabase);
            ingredientGroupEntityBuilder.Create();
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {

            var ingredientGroupEntityBuilder = new IngredientGroupEntityBuilder(migrationBuilder, ActiveDatabase);
            ingredientGroupEntityBuilder.Drop();
        }
    }
}
