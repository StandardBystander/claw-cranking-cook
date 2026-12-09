@icon("res://addons/at-icons/node3d/apple.svg")
class_name IngredientComponent
extends Area3D


@export var type: String
@export var amount: int

@export var grab_component: GrabComponent


func _ready() -> void:
	for sibling in get_parent().get_children():
		if sibling is GrabComponent:
			grab_component = sibling
			return
	print("Warning: No grab component found. Defaulting to null.")
