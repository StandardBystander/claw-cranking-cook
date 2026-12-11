extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.level = $SubViewportContainer/SubViewport.get_child(0)
