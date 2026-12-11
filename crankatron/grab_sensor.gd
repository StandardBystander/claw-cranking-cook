@icon("res://addons/at-icons/node3d/git_fork.svg")
class_name GrabSensor
extends Area3D


var _object: GrabComponent = null
var object: GrabComponent:
	get:
		return _object
	set(value):
		if _object != null:
			object.exit_grab()
		if value != null:
			value.enter_grab(self)
		_object = value
