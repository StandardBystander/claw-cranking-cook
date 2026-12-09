@icon ("res://addons/at-icons/control/rotate.svg")
extends Control


signal cranked(value: float)

@export var revolution_value: float = 1

var is_pressed := false
var click_offset := 0.0

var angle_to_mouse: float:
	get:
		return global_position.angle_to_point(get_global_mouse_position())


func _physics_process(_delta: float) -> void:
	if is_pressed:
		var new_angle = angle_to_mouse - click_offset
		var angle_delta = new_angle - offset_transform_rotation
		
		if abs(angle_delta) < PI * 1.5:
			cranked.emit(revolution_value * (angle_delta / PI / 2))
		offset_transform_rotation += angle_delta


func _on_button_button_up() -> void:
	$TextureRect/Button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	is_pressed = false


func _on_button_button_down() -> void:
	click_offset = angle_to_mouse - offset_transform_rotation
	$TextureRect/Button.mouse_default_cursor_shape = Control.CURSOR_CAN_DROP
	is_pressed = true
