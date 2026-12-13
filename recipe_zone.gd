@icon("res://addons/at-icons/node3d/knife.svg")
class_name RecipeZone
extends Area3D


@export var recipes: Array[Recipe]
@export var making_seconds: float = 0.01

var current_ingredients: Dictionary[String, float]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MakingTimer.wait_time = making_seconds


func make(recipe: Recipe) -> void:
	var ingredient_nodes: Array[IngredientComponent]
	ingredient_nodes.assign(get_overlapping_areas())
	
	for node in ingredient_nodes:
		if node.grab_component != null:
			node.grab_component.can_grab = true
	
	# Assume all ingredient nodes of a type are of the same amount and the
	# recipe calls for a multiple of that amount (scope constraints, hooray!)
	
	# Free ingredients consumed in making the recipe
	for ingredient in recipe.required:
		var required_amount := recipe.required[ingredient]
		
		var relevant_ingredients: Array[IngredientComponent]
		relevant_ingredients.assign(ingredient_nodes.filter(
			func(node: IngredientComponent): return node.type == ingredient
		))
		
		for ingredient_node in relevant_ingredients:
			required_amount -= ingredient_node.amount
			ingredient_node.get_parent().queue_free()
			
			if required_amount <= 0:
				break
	
	var result = recipe.result.instantiate() as Node3D
	result.position = ingredient_nodes[0].global_position
	
	Global.level.add_child.call_deferred(result)


func add_ingredient(type: String, amount: float):
	if type in current_ingredients:
		current_ingredients[type] += amount
	else:
		current_ingredients[type] = amount
	
	print(current_ingredients)
	check_recipes()


func check_recipes() -> void:
	for recipe in recipes:
		if recipe.can_make(current_ingredients):
			for ingredient_area in get_overlapping_areas():
				ingredient_area = ingredient_area as IngredientComponent
				if ingredient_area.grab_component != null:
					(ingredient_area as IngredientComponent).grab_component.can_grab = false
			
			$MakingTimer.start()


func _on_area_entered(area: Area3D) -> void:
	if area is not IngredientComponent:
		return
	
	var ingredient = area as IngredientComponent
	add_ingredient(ingredient.type, ingredient.amount)


func _on_area_exited(area: Area3D) -> void:
	if area is not IngredientComponent:
		return
	
	var ingredient: IngredientComponent = area as IngredientComponent
	
	if ingredient.grab_component != null:
		ingredient.grab_component.can_grab = true
	
	# Bizzare edge case I never expect to occur
	if ingredient.type not in current_ingredients:
		print("what the heeeeck?")
		return
	
	current_ingredients[ingredient.type] -= ingredient.amount
	
	if current_ingredients[ingredient.type] == 0:
		current_ingredients.erase(ingredient.type)

# Called when the cooldown for cooking expires and 
# immediately tries cooking the first valid recipe it finds.
func _on_making_timer_timeout() -> void:
	for recipe in recipes:
		if recipe.can_make(current_ingredients):
			make(recipe)
			return
