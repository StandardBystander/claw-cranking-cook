@icon("res://addons/at-icons/node3d/git_fork.svg")
class_name GrabSensor
extends Area3D


var _object: GrabComponent = null
var object: GrabComponent:
	get:
		return _object
	set(value):
		if _object != null:
			object.exit_grab(self)
		if value != null:
			value.enter_grab(self)
		_object = value

# Grab sensor > Extender > Base > Camera3D > Crankatron
@onready var wielder: Node3D = get_parent().get_parent().get_parent().get_parent()
