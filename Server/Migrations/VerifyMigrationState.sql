-- Verify Migration State Script
-- Run this in SQL Server Management Studio or your database tool

-- 1. Check migration history
SELECT * FROM __EFMigrationsHistory 
WHERE MigrationId LIKE 'GIBS.Module.Recipe%'
ORDER BY MigrationId;

-- 2. Check if GIBSRecipe_IngredientGroup table exists
SELECT 
	CASE 
		WHEN EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[GIBSRecipe_IngredientGroup]') AND type in (N'U'))
		THEN 'Table EXISTS'
		ELSE 'Table DOES NOT EXIST'
	END AS [GIBSRecipe_IngredientGroup Status];

-- 3. Check if IngredientGroupId column exists in GIBSRecipeIngredient
SELECT 
	CASE 
		WHEN EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[GIBSRecipeIngredient]') AND name = 'IngredientGroupId')
		THEN 'Column EXISTS'
		ELSE 'Column DOES NOT EXIST'
	END AS [IngredientGroupId Status];

-- 4. Check if SortOrder column exists in GIBSRecipeIngredient
SELECT 
	CASE 
		WHEN EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[GIBSRecipeIngredient]') AND name = 'SortOrder')
		THEN 'Column EXISTS'
		ELSE 'Column DOES NOT EXIST'
	END AS [SortOrder Status];

-- 5. Show actual columns in GIBSRecipeIngredient table
SELECT 
	c.name AS ColumnName,
	t.name AS DataType,
	c.max_length AS MaxLength,
	c.is_nullable AS IsNullable
FROM sys.columns c
INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
WHERE c.object_id = OBJECT_ID(N'[dbo].[GIBSRecipeIngredient]')
ORDER BY c.column_id;
