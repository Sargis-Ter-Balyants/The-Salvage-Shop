class_name SalvageObject
extends Resource
## Immutable item definition. Owned conditions and work marks live in the save.

@export var id: String
@export var display_name: String
@export var category: String
@export var rarity: int
@export var value: int
@export var source: String
@export var recipe: Array[String]
@export var tools: Array[String]
@export var material_cost: Dictionary
@export var bonus: String
@export var bonus_value: float
@export_multiline var story: String


func as_view() -> Dictionary:
	return {
		"id": id, "name": display_name, "category": category, "rarity": rarity,
		"value": value, "location": source, "recipe": recipe, "tools": tools,
		"cost": material_cost, "bonus": bonus, "bonus_value": bonus_value, "story": story,
		"difficulty": rarity + 1,
	}
