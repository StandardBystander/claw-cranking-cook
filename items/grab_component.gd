@icon("res://addons/at-icons/node3d/hand.svg")
class_name GrabComponent
extends Area3D


@export var visual_node: Node3D
@export_range(0, 1) var grab_threshold: float


func enter_grab(grab_sensor: Area3D) -> void:
	var visual_clone = visual_node.duplicate()
	grab_sensor.add_child(visual_clone)
	
	get_parent_node_3d().visible = false


func exit_grab(grab_sensor: Area3D) -> void:
	get_parent_node_3d().visible = true
	
	# The sensor should have 2 children at this point: CollisionShape3D and the visual clone
	grab_sensor.get_child(1).queue_free()
	get_parent_node_3d().global_position = grab_sensor.global_position
