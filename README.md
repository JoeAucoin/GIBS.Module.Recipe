# GIBS Recipe Module for Oqtane

An Oqtane module for creating, organizing, and displaying recipes.

## Features

- Display featured recipes and browse recipes by category or tag.
- Manage recipes, ingredients, measuring units, categories, and tags.
- Add recipe ingredients, preparation steps, and images.
- Configure featured recipes, image storage and sizing, and recipe counts.
- Organize ingredients into groups (see the database note below).

## Requirements

- Oqtane Framework 11.0.0 and .NET 11.
- For development, the .NET 11 SDK and a sibling `oqtane.framework` checkout with its server built in Debug for `net11.0`. The module references Oqtane assemblies and the host's `SixLabors.ImageSharp` assembly from that output.

## Installation and configuration

1. Install the release package from `Package` using the Oqtane module installation process.
2. Add the Recipe module to a page and configure its settings, including the image folder and featured recipe options.
3. Use the module's editing actions to manage recipes and related data.

## Development and packaging

Build the Client and Server projects directly in Visual Studio or from the repository root:

```powershell
dotnet build Client\GIBS.Module.Recipe.Client.csproj -c Release
dotnet build Server\GIBS.Module.Recipe.Server.csproj -c Release
```

The Package project's post-build scripts create a release package and deploy it into the sibling `oqtane.framework` checkout. Debug builds also copy module files into that checkout. Do not build the Package project or the entire solution if the framework checkout must remain unchanged. After a successful release pack, the scripts remove older versioned Recipe packages from the local `Package` folder.

## Database note

The existing ingredient-group migration creates the group table but does not add `IngredientGroupId` and `SortOrder` to `GIBSRecipeIngredient`, although the model expects these columns. Verify the database schema before using this release; otherwise recipe queries may fail. `Server/Migrations/VerifyMigrationState.sql` is a SQL Server-specific verification aid. Do not apply a manual fix without checking the database provider, tenant schema, and migration history.

## Repository structure

- `Client`: Razor components and client services.
- `Server`: controllers, services, repositories, migrations, and static assets.
- `Shared`: shared models and interfaces.
- `Package`: module package definition and build/deployment scripts.

## License

See [LICENSE.txt](LICENSE.txt).
