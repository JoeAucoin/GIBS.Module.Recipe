-- Manual Fix: Add Missing Columns to GIBSRecipeIngredient
-- Run this SQL script to complete the 1.0.3 migration

-- Add IngredientGroupId column if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[GIBSRecipeIngredient]') AND name = 'IngredientGroupId')
BEGIN
	ALTER TABLE [GIBSRecipeIngredient] ADD [IngredientGroupId] INT NULL
	PRINT 'Added IngredientGroupId column'
END
ELSE
BEGIN
	PRINT 'IngredientGroupId column already exists'
END

-- Add SortOrder column with DEFAULT constraint if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.columns WHERE object_id = OBJECT_ID(N'[dbo].[GIBSRecipeIngredient]') AND name = 'SortOrder')
BEGIN
	ALTER TABLE [GIBSRecipeIngredient] 
	ADD [SortOrder] INT NOT NULL 
	CONSTRAINT [DF_GIBSRecipeIngredient_SortOrder] DEFAULT 0 WITH VALUES
	PRINT 'Added SortOrder column with default value'
END
ELSE
BEGIN
	PRINT 'SortOrder column already exists'
END

-- Add foreign key if it doesn't exist
IF NOT EXISTS (SELECT * FROM sys.foreign_keys WHERE name = 'FK_GIBSRecipeIngredient_IngredientGroup')
BEGIN
	ALTER TABLE [GIBSRecipeIngredient]
	ADD CONSTRAINT [FK_GIBSRecipeIngredient_IngredientGroup] 
	FOREIGN KEY ([IngredientGroupId]) 
	REFERENCES [GIBSRecipe_IngredientGroup]([IngredientGroupId]) 
	ON DELETE NO ACTION
	PRINT 'Added foreign key constraint'
END
ELSE
BEGIN
	PRINT 'Foreign key constraint already exists'
END

-- Verify the changes
PRINT ''
PRINT '=== VERIFICATION ==='
SELECT 
	c.name AS ColumnName,
	t.name AS DataType,
	c.is_nullable AS IsNullable,
	ISNULL(dc.definition, 'No default') AS DefaultValue
FROM sys.columns c
INNER JOIN sys.types t ON c.user_type_id = t.user_type_id
LEFT JOIN sys.default_constraints dc ON c.object_id = dc.parent_object_id AND c.column_id = dc.parent_column_id
WHERE c.object_id = OBJECT_ID(N'[dbo].[GIBSRecipeIngredient]')
  AND c.name IN ('IngredientGroupId', 'SortOrder')
ORDER BY c.name;
