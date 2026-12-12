extends Area3D


var parented: bool = false


func _on_area_entered(area: Area3D) -> void:
	if not parented:
		position = Vector3.ZERO
		reparent.call_deferred(area)
		parented = true
