@tool
@icon("res://addons/at-icons/node3d/fire.svg")
extends Area3D


@export var enabled: bool:
	get:
		return monitoring
	set(value):
		if is_node_ready():
			$Sprite3D.visible = value
			$RecipeZone.monitoring = value
			monitoring = value


func _ready() -> void:
	enabled = enabled


func _on_area_entered(area: Area3D) -> void:
	if Engine.is_editor_hint():
		return
	if area.get_parent().is_queued_for_deletion():
		return
	
	# Check if pan (or other fireproof object) is blocking the flames from reaching the area
	var raycast: RayCast3D = $RayCast3D
	raycast.target_position = to_local(area.global_position)
	raycast.force_raycast_update()
	
	if raycast.get_collider() != null and raycast.get_collider().is_in_group("Fireproof"):
		return
	
	if not area.get_parent().is_in_group("Fireproof"):
		area.get_parent().queue_free()
		print("burned")
		# TODO: make burn animation
