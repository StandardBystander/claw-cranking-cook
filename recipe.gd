class_name Recipe
extends Resource


# Ingredients required for the recipe
@export var required: Dictionary[String, float]

# Secondary list of ingredients of which N are required for the recipe
# (Currently only planned to be used for making fruit salad)
@export var n_of: Dictionary[String, float]
@export var n: int

@export var result: PackedScene


# Currently assume no recipe will both require something
# and have it in n_of due to scope limitations
func can_make(available: Dictionary[String, float]) -> bool:
	for ingredient in required:
		if ingredient not in available or available[ingredient] < required[ingredient]:
			return false
	
	var count := 0
	for ingredient in n_of:
		if ingredient in available and available[ingredient] >= n_of[ingredient]:
			count += 1
	
	return count >= n
