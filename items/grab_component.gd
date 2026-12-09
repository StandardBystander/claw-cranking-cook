@icon("res://addons/at-icons/node3d/hand.svg")
class_name GrabComponent
extends Area3D


@export var position_offset: Vector3
@export_custom(PROPERTY_HINT_RANGE,
		"-360,360,0.1,or_greater,or_less,radians") var rotation_offset: Vector3

@export_range(0, 1) var grab_threshold: float

var can_grab := true
var ingredient_component: IngredientComponent


func _ready() -> void:
	var has_ingredient := false
	var has_collider := get_child_count() > 0
	
	for sibling in get_parent().get_children():
		if not has_ingredient and sibling is IngredientComponent:
			ingredient_component = sibling
		if not has_collider and sibling is CollisionShape3D:
			add_child.call_deferred(sibling.duplicate())
		
		if has_ingredient and has_collider:
			return
	
	if not has_ingredient:
		print("Warning: No ingredient component found. Defaulting to null.")


func enter_grab(grab_sensor: Area3D) -> void:
	if not can_grab:
		return
	
	if ingredient_component != null:
		ingredient_component.monitorable = false
	
	var parent = get_parent_node_3d()
	
	# This shouldn't EVER happen
	if parent == null:
		return
	
	if get_parent() is RigidBody3D:
		(get_parent() as RigidBody3D).freeze = true
	
	get_parent().reparent(grab_sensor)
	
	get_parent_node_3d().position = position_offset
	get_parent_node_3d().rotation = rotation_offset


func exit_grab(grab_sensor: Area3D) -> void:
	if not can_grab:
		return
	
	if ingredient_component != null:
		ingredient_component.monitorable = true
	
	if get_parent() is RigidBody3D:
		(get_parent() as RigidBody3D).freeze = false
	
	# Grab sensor > Extender > Base > Camera3D > Crankatron > Main Level
	# TODO: Find less sloppy solution
	get_parent().reparent(
		grab_sensor.get_parent().get_parent().get_parent().get_parent().get_parent()
	)
