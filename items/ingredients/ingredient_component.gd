@icon("res://addons/at-icons/node3d/apple.svg")
class_name IngredientComponent
extends Area3D


@export var type: String
@export var amount: float

var grab_component: GrabComponent


func _ready() -> void:
	var has_grab := false
	var has_collider := get_child_count() > 0
	
	for sibling in get_parent().get_children():
		if not has_grab and sibling is GrabComponent:
			grab_component = sibling
			has_grab = true
		if not has_collider and sibling is CollisionShape3D:
			add_child.call_deferred(sibling.duplicate())
			has_collider = true
		
		if has_grab and has_collider:
			return
