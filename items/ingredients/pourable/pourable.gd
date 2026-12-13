@icon("res://addons/at-icons/node3d/sphere.svg")
@tool
class_name Pourable
extends RigidBody3D


# How many times bigger this pourable needs to be to absorb another pourable
const CONSUME_RATIO: float = 1.3

@export var pour_data: PourData = PourData.new()

@export var milliliters: float:
	get:
		return 0.0 if ingredient == null else ingredient.amount
	set(value):
		if not is_inside_tree():
			return
		ingredient.amount = value
		value = max(value, 0.1)
	
		scale.x = pow(value, 1/3.0 if pour_data.is_powder else 1/2.0) * pour_data.scale_multiplier
		scale.z = scale.x
		
		if pour_data.is_powder:
			$CSGCylinder3D.height = 0.01 * scale.x
			$CSGCylinder3D.position.y = 0.005 * scale.x

@onready var ingredient: IngredientComponent = $IngredientComponent


func _ready() -> void:
	$CSGCylinder3D.material.albedo_color = pour_data.color

	$Sprite3D.scale = Vector3(
		pour_data.texture_scale, 
		pour_data.texture_scale, 
		pour_data.texture_scale
	)
	$Sprite3D.offset = pour_data.texture_offset
	$Sprite3D.set_deferred("texture", pour_data.top_texture)
	
	if pour_data.is_powder:
		$CSGCylinder3D.cone = true


func _on_body_entered(body: Node) -> void:
	if body is not Pourable:
		return
	
	var other: Pourable = body
	
	if other.ingredient.type == ingredient.type and scale.x / other.scale.x >= CONSUME_RATIO:
		milliliters += other.milliliters
		other.milliliters = 0
		
		other.queue_free()
