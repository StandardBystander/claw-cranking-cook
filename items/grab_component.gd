@icon("res://addons/at-icons/node3d/hand.svg")
class_name GrabComponent
extends Area3D


@export var position_offset: Vector3
@export_custom(PROPERTY_HINT_RANGE,
		"-360,360,0.1,or_greater,or_less,radians") var rotation_offset: Vector3

@export_range(0, 1) var grab_threshold: float
@export var can_grab := true

var ingredient_component: IngredientComponent


func _ready() -> void:
	var has_ingredient := false
	var has_collider := get_child_count() > 0
	
	for sibling in get_parent().get_children():
		if not has_ingredient and sibling is IngredientComponent:
			ingredient_component = sibling
			has_ingredient = true
		if not has_collider and sibling is CollisionShape3D:
			add_child.call_deferred(sibling.duplicate())
			has_collider = true
		
		if has_ingredient and has_collider:
			return
	
	if not has_ingredient:
		print(
			get_parent().name, "/", name,
			" Warning: No ingredient component found. Defaulting to null."
		)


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


func exit_grab(grab_sensor: GrabSensor) -> void:
	if not can_grab:
		return
	
	if ingredient_component != null:
		ingredient_component.monitorable = true
	
	if get_parent() is RigidBody3D:
		(get_parent() as RigidBody3D).freeze = false
	
	get_parent().reparent(grab_sensor.wielder.get_parent())


# Since grabComponent can only detect the player physics
# layer, this should only be activated by ClawSensor


func _on_area_entered(_area: Area3D) -> void:
	print("can grab ", get_parent().name)


func _on_area_exited(_area: Area3D) -> void:
	print("cant grab ", get_parent().name)
