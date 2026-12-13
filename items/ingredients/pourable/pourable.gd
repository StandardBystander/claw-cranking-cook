@icon("res://addons/at-icons/node3d/sphere.svg")
class_name Pourable
extends RigidBody3D


# How many times bigger this pourable needs to be to absorb another pourable
const CONSUME_RATIO: float = 5

@export var pour_data: PourData = PourData.new()

var milliliters: float:
	get:
		return ingredient.amount
	set(value):
		ingredient.amount = value
		value = max(value, 0.1)
		
		scale.x = pow(value, 1/3.0)
		scale.z = scale.x

@onready var ingredient: IngredientComponent = $IngredientComponent

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _ready() -> void:
	milliliters = ingredient.amount
	$CSGCylinder3D.material.albedo_color = pour_data.color

	$Sprite3D.scale = Vector3(
		pour_data.texture_scale, 
		pour_data.texture_scale, 
		pour_data.texture_scale
	)
	$Sprite3D.offset = pour_data.texture_offset
	$Sprite3D.set_deferred("texture", pour_data.top_texture)


func _on_body_entered(body: Node) -> void:
	if body is not Pourable:
		return
	
	var other: Pourable = body
	
	if other.ingredient.type == ingredient.type and scale.x / other.scale.x >= CONSUME_RATIO:
		milliliters += other.milliliters
		other.queue_free()
