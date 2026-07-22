# Ingredient Grouping UX Implementation Guide

## Overview
This guide will help you add ingredient grouping functionality to your Recipe module UI.

## Database Status
✅ Migration 1.0.3 Complete
✅ Tables Created:
- `GIBSRecipe_IngredientGroup` (IngredientGroupId, RecipeId, Name, SortOrder, ...)
- `GIBSRecipeIngredient` now has:
  - `IngredientGroupId` (INT NULL)
  - `SortOrder` (INT NOT NULL DEFAULT 0)

## Step-by-Step Implementation

### 1. Add IngredientGroup Methods to IRecipeService

Add these methods to `Shared/Interfaces/IRecipeService.cs`:

```csharp
// IngredientGroup CRUD
Task<List<IngredientGroup>> GetIngredientGroupsAsync(int recipeId, int moduleId);
Task<IngredientGroup> GetIngredientGroupAsync(int ingredientGroupId, int moduleId);
Task<IngredientGroup> AddIngredientGroupAsync(IngredientGroup ingredientGroup);
Task<IngredientGroup> UpdateIngredientGroupAsync(IngredientGroup ingredientGroup);
Task DeleteIngredientGroupAsync(int ingredientGroupId, int moduleId);
```

### 2. Implement in ServerRecipeService

Add to `Server/Services/RecipeService.cs`:

```csharp
// IngredientGroup CRUD
public async Task<List<IngredientGroup>> GetIngredientGroupsAsync(int recipeId, int moduleId)
{
	using var db = await _factory.CreateDbContextAsync();
	return await db.IngredientGroup
		.Where(ig => ig.RecipeId == recipeId && ig.ModuleId == moduleId)
		.OrderBy(ig => ig.SortOrder)
		.ToListAsync();
}

public async Task<IngredientGroup> GetIngredientGroupAsync(int ingredientGroupId, int moduleId)
{
	using var db = await _factory.CreateDbContextAsync();
	return await db.IngredientGroup
		.FirstOrDefaultAsync(ig => ig.IngredientGroupId == ingredientGroupId && ig.ModuleId == moduleId);
}

public async Task<IngredientGroup> AddIngredientGroupAsync(IngredientGroup ingredientGroup)
{
	using var db = await _factory.CreateDbContextAsync();
	db.IngredientGroup.Add(ingredientGroup);
	await db.SaveChangesAsync();
	return ingredientGroup;
}

public async Task<IngredientGroup> UpdateIngredientGroupAsync(IngredientGroup ingredientGroup)
{
	using var db = await _factory.CreateDbContextAsync();
	db.Entry(ingredientGroup).State = EntityState.Modified;
	await db.SaveChangesAsync();
	return ingredientGroup;
}

public async Task DeleteIngredientGroupAsync(int ingredientGroupId, int moduleId)
{
	using var db = await _factory.CreateDbContextAsync();
	var ingredientGroup = await db.IngredientGroup
		.FirstOrDefaultAsync(ig => ig.IngredientGroupId == ingredientGroupId && ig.ModuleId == moduleId);
	if (ingredientGroup != null)
	{
		db.IngredientGroup.Remove(ingredientGroup);
		await db.SaveChangesAsync();
	}
}
```

### 3. Implement in ClientRecipeService

Add to `Client/Services/RecipeService.cs`:

```csharp
// IngredientGroup CRUD
public async Task<List<IngredientGroup>> GetIngredientGroupsAsync(int recipeId, int moduleId)
{
	return await _http.GetJsonAsync<List<IngredientGroup>>($"{ApiUrl}?recipeid={recipeId}&moduleid={moduleId}&entityid=ingredientgroup");
}

public async Task<IngredientGroup> GetIngredientGroupAsync(int ingredientGroupId, int moduleId)
{
	return await _http.GetJsonAsync<IngredientGroup>($"{ApiUrl}/{ingredientGroupId}?moduleid={moduleId}&entityid=ingredientgroup");
}

public async Task<IngredientGroup> AddIngredientGroupAsync(IngredientGroup ingredientGroup)
{
	return await _http.PostJsonAsync<IngredientGroup>($"{ApiUrl}?entityid=ingredientgroup", ingredientGroup);
}

public async Task<IngredientGroup> UpdateIngredientGroupAsync(IngredientGroup ingredientGroup)
{
	return await _http.PutJsonAsync<IngredientGroup>($"{ApiUrl}/{ingredientGroup.IngredientGroupId}?entityid=ingredientgroup", ingredientGroup);
}

public async Task DeleteIngredientGroupAsync(int ingredientGroupId, int moduleId)
{
	await _http.DeleteAsync($"{ApiUrl}/{ingredientGroupId}?moduleid={moduleId}&entityid=ingredientgroup");
}
```

### 4. Add Controller Endpoint

Add to `Server/Controllers/RecipeController.cs`:

```csharp
// GET: api/Recipe/ingredientgroups?recipeid=1&moduleid=1
[HttpGet]
[Authorize(Policy = "ViewModule")]
public async Task<IActionResult> GetIngredientGroups(int recipeId, int moduleId, string entityid)
{
	if (entityid == "ingredientgroup")
	{
		var groups = await _RecipeService.GetIngredientGroupsAsync(recipeId, moduleId);
		return Ok(groups);
	}
	// ... existing code
}

[HttpPost]
[Authorize(Policy = "EditModule")]
public async Task<IActionResult> Post([FromBody] dynamic payload, string entityid)
{
	if (entityid == "ingredientgroup")
	{
		var group = JsonSerializer.Deserialize<IngredientGroup>(payload.ToString());
		group = await _RecipeService.AddIngredientGroupAsync(group);
		return Ok(group);
	}
	// ... existing code
}

[HttpPut("{id}")]
[Authorize(Policy = "EditModule")]
public async Task<IActionResult> Put(int id, [FromBody] dynamic payload, string entityid)
{
	if (entityid == "ingredientgroup")
	{
		var group = JsonSerializer.Deserialize<IngredientGroup>(payload.ToString());
		group = await _RecipeService.UpdateIngredientGroupAsync(group);
		return Ok(group);
	}
	// ... existing code
}

[HttpDelete("{id}")]
[Authorize(Policy = "EditModule")]
public async Task<IActionResult> Delete(int id, int moduleId, string entityid)
{
	if (entityid == "ingredientgroup")
	{
		await _RecipeService.DeleteIngredientGroupAsync(id, moduleId);
		return Ok();
	}
	// ... existing code
}
```

### 5. Update Edit.razor - Add Group Management UI

In the Ingredients TabPanel, **BEFORE** the ingredient entry form, add:

```razor
<TabPanel Name="Ingredients">
	<!-- NEW: Ingredient Groups Management -->
	<div class="card mt-3 mb-3">
		<div class="card-header">
			<strong>Ingredient Groups</strong>
			<button type="button" class="btn btn-sm btn-success float-end" 
					@onclick="AddNewGroup">+ Add Group</button>
		</div>
		<div class="card-body">
			@if (_ingredientGroups != null && _ingredientGroups.Any())
			{
				<div class="list-group">
					@foreach (var group in _ingredientGroups.OrderBy(g => g.SortOrder))
					{
						<div class="list-group-item d-flex justify-content-between align-items-center">
							@if (_editingGroupId == group.IngredientGroupId)
							{
								<input class="form-control form-control-sm me-2" style="max-width: 300px;" 
									   @bind="_editingGroupName" />
								<div>
									<button type="button" class="btn btn-sm btn-success me-1" 
											@onclick="() => SaveGroupEdit()">Save</button>
									<button type="button" class="btn btn-sm btn-secondary" 
											@onclick="CancelGroupEdit">Cancel</button>
								</div>
							}
							else
							{
								<span><strong>@group.Name</strong> (@GetGroupIngredientCount(group.IngredientGroupId) ingredients)</span>
								<div>
									<button type="button" class="btn btn-sm btn-primary me-1" 
											@onclick="() => EditGroup(group)">Edit</button>
									<button type="button" class="btn btn-sm btn-danger me-1" 
											@onclick="() => DeleteGroup(group.IngredientGroupId)">Delete</button>
									@if (_ingredientGroups.IndexOf(group) > 0)
									{
										<button type="button" class="btn btn-sm btn-outline-secondary me-1" 
												@onclick="() => MoveGroupUp(group)">↑</button>
									}
									@if (_ingredientGroups.IndexOf(group) < _ingredientGroups.Count - 1)
									{
										<button type="button" class="btn btn-sm btn-outline-secondary" 
												@onclick="() => MoveGroupDown(group)">↓</button>
									}
								</div>
							}
						</div>
					}
				</div>
			}
			else
			{
				<p class="text-muted">No groups created yet. Groups help organize ingredients (e.g., "Sauce", "Meatballs").</p>
			}
		</div>
	</div>

	<!-- EXISTING: Add/Edit Ingredient Form -->
	<div class="card mt-3">
		<div class="card-header">@(_editingIngredient == null ? "Add New Ingredient" : "Edit Ingredient")</div>
		<div class="card-body">
			<!-- ADD THIS NEW ROW for Group Selection -->
			<div class="row mb-2">
				<div class="col">
					<Label For="ingredientGroup" HelpText="Optionally assign to a group">Group (Optional):</Label>
					<select id="ingredientGroup" class="form-select" @bind="@_newRecipeIngredient.IngredientGroupId">
						<option value="">- No Group -</option>
						@if (_ingredientGroups != null)
						{
							@foreach (var group in _ingredientGroups.OrderBy(g => g.SortOrder))
							{
								<option value="@group.IngredientGroupId">@group.Name</option>
							}
						}
					</select>
				</div>
			</div>

			<!-- EXISTING ROWS: Ingredient, Quantity, Unit, Notes -->
			...
		</div>
	</div>

	<!-- MODIFY: Ingredient Table Display -->
	@if (_ingredientGroups != null && _ingredientGroups.Any())
	{
		<!-- Grouped Display -->
		@foreach (var group in _ingredientGroups.OrderBy(g => g.SortOrder))
		{
			<h5 class="mt-4">@group.Name</h5>
			<table class="table table-striped">
				<thead>
					<tr>
						<th>Ingredient</th>
						<th>Quantity</th>
						<th>Unit</th>
						<th>Notes</th>
						<th></th>
					</tr>
				</thead>
				<tbody>
					@foreach (var ri in _recipeIngredients.Where(i => i.IngredientGroupId == group.IngredientGroupId).OrderBy(i => i.SortOrder))
					{
						<tr>
							<td>@ri.Ingredient.Name</td>
							<td>@ri.Quantity</td>
							<td>@ri.Unit.Name</td>
							<td>@ri.Notes</td>
							<td>
								<button type="button" class="btn btn-sm btn-primary" @onclick="() => EditIngredient(ri)">Edit</button>
								<button type="button" class="btn btn-sm btn-danger" @onclick="() => DeleteIngredient(ri.RecipeIngredientId)">Delete</button>
							</td>
						</tr>
					}
				</tbody>
			</table>
		}

		<!-- Ungrouped Ingredients -->
		@if (_recipeIngredients.Any(i => i.IngredientGroupId == null))
		{
			<h5 class="mt-4">Ungrouped Ingredients</h5>
			<table class="table table-striped">
				<!-- same table structure as above, but filter by i.IngredientGroupId == null -->
			</table>
		}
	}
	else
	{
		<!-- Original flat table if no groups exist -->
		<table class="table table-striped">
			<!-- existing table code -->
		</table>
	}
</TabPanel>
```

### 6. Add Code-Behind Methods to Edit.razor

Add these fields and methods:

```csharp
@code {
	// Add these fields
	private List<IngredientGroup> _ingredientGroups;
	private int? _editingGroupId;
	private string _editingGroupName;

	// Add to OnInitializedAsync or LoadIngredients
	private async Task LoadIngredientGroups()
	{
		if (_id > 0)
			_ingredientGroups = await RecipeService.GetIngredientGroupsAsync(_id, ModuleState.ModuleId);
	}

	private async Task AddNewGroup()
	{
		var newGroup = new IngredientGroup
		{
			RecipeId = _id,
			ModuleId = ModuleState.ModuleId,
			Name = "New Group",
			SortOrder = (_ingredientGroups?.Max(g => g.SortOrder) ?? 0) + 1
		};
		await RecipeService.AddIngredientGroupAsync(newGroup);
		await LoadIngredientGroups();
		StateHasChanged();
	}

	private void EditGroup(IngredientGroup group)
	{
		_editingGroupId = group.IngredientGroupId;
		_editingGroupName = group.Name;
		StateHasChanged();
	}

	private async Task SaveGroupEdit()
	{
		if (_editingGroupId.HasValue && !string.IsNullOrWhiteSpace(_editingGroupName))
		{
			var group = _ingredientGroups.FirstOrDefault(g => g.IngredientGroupId == _editingGroupId.Value);
			if (group != null)
			{
				group.Name = _editingGroupName;
				await RecipeService.UpdateIngredientGroupAsync(group);
				await LoadIngredientGroups();
			}
		}
		CancelGroupEdit();
	}

	private void CancelGroupEdit()
	{
		_editingGroupId = null;
		_editingGroupName = null;
		StateHasChanged();
	}

	private async Task DeleteGroup(int groupId)
	{
		// Optional: Check if group has ingredients and warn user
		await RecipeService.DeleteIngredientGroupAsync(groupId, ModuleState.ModuleId);
		await LoadIngredientGroups();
		StateHasChanged();
	}

	private async Task MoveGroupUp(IngredientGroup group)
	{
		var orderedGroups = _ingredientGroups.OrderBy(g => g.SortOrder).ToList();
		var index = orderedGroups.IndexOf(group);
		if (index > 0)
		{
			var temp = orderedGroups[index - 1].SortOrder;
			orderedGroups[index - 1].SortOrder = group.SortOrder;
			group.SortOrder = temp;

			await RecipeService.UpdateIngredientGroupAsync(group);
			await RecipeService.UpdateIngredientGroupAsync(orderedGroups[index - 1]);
			await LoadIngredientGroups();
			StateHasChanged();
		}
	}

	private async Task MoveGroupDown(IngredientGroup group)
	{
		var orderedGroups = _ingredientGroups.OrderBy(g => g.SortOrder).ToList();
		var index = orderedGroups.IndexOf(group);
		if (index < orderedGroups.Count - 1)
		{
			var temp = orderedGroups[index + 1].SortOrder;
			orderedGroups[index + 1].SortOrder = group.SortOrder;
			group.SortOrder = temp;

			await RecipeService.UpdateIngredientGroupAsync(group);
			await RecipeService.UpdateIngredientGroupAsync(orderedGroups[index + 1]);
			await LoadIngredientGroups();
			StateHasChanged();
		}
	}

	private int GetGroupIngredientCount(int groupId)
	{
		return _recipeIngredients?.Count(i => i.IngredientGroupId == groupId) ?? 0;
	}
}
```

## Usage Flow

1. **Edit a Recipe**
2. **Go to Ingredients tab**
3. **Click "+ Add Group"** to create groups like "Chicken Meatballs", "Marry Me Sauce"
4. **Add ingredients** and select which group they belong to
5. **Reorder groups** using ↑ ↓ buttons
6. **View** ingredients organized by group

## Result

Your recipe edit screen will now show:
```
[Ingredient Groups]
  Chicken Meatballs (7 ingredients) [Edit] [Delete] [↓]
  Marry Me Sauce (8 ingredients) [Edit] [Delete] [↑]

[Add New Ingredient]
  Group (Optional): [Dropdown: No Group, Chicken Meatballs, Marry Me Sauce]
  Ingredient: [Dropdown]
  Quantity: [Input]
  ...

[Chicken Meatballs]
  butter | 2 | Tbsp | salted | [Edit] [Delete]
  breadcrumbs | 0.5 | cup | toasted | [Edit] [Delete]
  ...

[Marry Me Sauce]
  garlic | 3 | cloves | minced | [Edit] [Delete]
  ...
```

---

Would you like me to implement any of these steps for you automatically?
