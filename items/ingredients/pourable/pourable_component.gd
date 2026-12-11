@icon("res://addons/at-icons/node3d/potion.svg")
class_name FluidContainerComponent
extends Node3D


@export var volume: float
@export var radius: float
@export var pour_data: PourData

var ingredient: IngredientComponent
var lid_normal: Vector3:
	get:
		return global_position - get_parent_node_3d().global_position

@onready var spill_vector: RayCast3D = $SpillVector
@onready var spill: CSGCylinder3D = $SpillVector/Spill
@onready var recipe_zone_detector: RayCast3D = $SpillVector/RecipeZoneDetector

@onready var pourable_instance = preload("res://items/ingredients/pourable/pourable.tscn")


func _ready() -> void:
	if pour_data == null:
		print(
			get_parent().name, "/", name,
			" Warning: No pouring resource found. Using default..."
		)
		pour_data = PourData.new()
	
	spill.material.albedo_color = pour_data.color
	
	for sibling in get_parent().get_children():
		if sibling is IngredientComponent:
			ingredient = sibling
			return
	
	print(
		get_parent().name, "/", name,
		" Warning: No ingredient component found. Deleting..."
	)
	queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
	global_rotation = Vector3.ZERO
	_update_spill_point()
	
	var fullness := ingredient.amount / volume
	
	if fullness == 0:
		return
	
	var spill_threshold := (1 - fullness) * PI / 2
	
	var lid_angle = lid_normal.angle_to(Vector3.UP)
	
	# No spilling
	if lid_angle < spill_threshold or ingredient.amount <= 0:
		spill.visible = false
		return
	
	var spill_rate = volume * pow(lid_angle - spill_threshold, pour_data.viscosity)
	
	if spill_rate > pour_data.surface_tension and ingredient.amount:
		spill.visible = true
		
		var transparency: float = min(spill_rate - pour_data.surface_tension, 1.0)
		spill.material.albedo_color.a = transparency * pour_data.color.a
		spill.radius = spill_rate / volume * 0.05 * fullness
		
		var amount = spill_rate * delta
		_pour(amount)
	else:
		spill.visible = false


func _update_spill_point() -> void:
	var lid_y_rotation = atan2(lid_normal.x, lid_normal.z)
	var lid_angle = lid_normal.angle_to(Vector3.UP)
	
	spill_vector.position.x = sin(lid_y_rotation)
	spill_vector.position.z = cos(lid_y_rotation)
	
	spill_vector.position *= radius * cos(lid_angle)
	
	spill_vector.position.y = -sin(lid_angle) * radius


func _pour(amount: float):
	amount = min(ingredient.amount, amount)
	ingredient.amount -= amount
	
	var surface: Object = spill_vector.get_collider()
	
	if surface == null:
		return
	
	var spill_point := spill_vector.get_collision_point()
	
	if surface is Pourable and (surface as Pourable).ingredient.type == ingredient.type:
		(surface as Pourable).milliliters += amount
		
		var recipe_zone: Object = recipe_zone_detector.get_collider()
		if recipe_zone != null and recipe_zone is RecipeZone:
			(recipe_zone as RecipeZone).current_ingredients[ingredient.type] += amount
			(recipe_zone as RecipeZone).check_recipes()
	else:
		var pourable: Pourable = pourable_instance.instantiate()
		
		pourable.position = spill_point
		pourable.pour_data = pour_data
		
		# This component's user's parent
		var grandparent: Node3D = get_parent().get_parent()
		
		if grandparent is GrabSensor:
			(grandparent as GrabSensor).wielder.add_sibling.call_deferred(pourable)
		else:
			grandparent.add_sibling.call_deferred(pourable)
		
		pourable.ready.connect(
			func(): 
				pourable.ingredient.type = ingredient.type
				pourable.ingredient.amount = amount
		)
