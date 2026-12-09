@icon("res://addons/at-icons/node3d/hand.svg")
class_name GrabComponent
extends Area3D


@export var visual_node: Node3D
@export var position_offset: Vector3
@export_custom(PROPERTY_HINT_RANGE,
		"-360,360,0.1,or_greater,or_less,radians") var rotation_offset: Vector3

@export_range(0, 1) var grab_threshold: float

var can_grab := true


func _ready() -> void:
	# Already has collider
	if get_child_count() > 0:
		return
	
	for sibling in get_parent().get_children():
		if sibling is CollisionShape3D:
			add_child.call_deferred(sibling.duplicate())


func enter_grab(grab_sensor: Area3D) -> void:
	if not can_grab:
		return
	
	var visual_clone = visual_node.duplicate()
	
	visual_clone.position = position_offset
	visual_clone.rotation = rotation_offset
	
	grab_sensor.add_child(visual_clone)
	
	get_parent_node_3d().visible = false


func exit_grab(grab_sensor: Area3D) -> void:
	if not can_grab:
		return
	
	get_parent_node_3d().visible = true
	
	# The sensor should have 2 children at this point: CollisionShape3D and the visual clone
	get_parent_node_3d().global_position = grab_sensor.get_child(1).global_position
	get_parent_node_3d().global_rotation = grab_sensor.get_child(1).global_rotation
	grab_sensor.get_child(1).queue_free()
