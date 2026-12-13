@icon("res://addons/at-icons/node/sawtooth_wave.svg")
extends Node


@export var break_threshold: float = 60.0
@export var break_scene: PackedScene

var rigid_body: RigidBody3D
var prev_speed: float = 0

var speed_delta: float

func _ready() -> void:
	if get_parent() is not RigidBody3D:
		print("FragileComponent parent is not RigidBody. Deleting...")
		queue_free()
	
	rigid_body = get_parent() as RigidBody3D
	
	rigid_body.contact_monitor = true
	rigid_body.max_contacts_reported = 1
	
	rigid_body.body_entered.connect(_on_rigid_body_body_entered)


func _physics_process(_delta: float) -> void:
	prev_speed = rigid_body.linear_velocity.length()


func _on_rigid_body_body_entered(_body: Node):
	var speed = rigid_body.linear_velocity.length()
	
	speed_delta = abs(speed - prev_speed) * Engine.physics_ticks_per_second
	
	if speed_delta >= break_threshold:
		rigid_body.queue_free()
		if break_scene != null:
			var broken = break_scene.instantiate()
			broken.transform = rigid_body.transform
			
			Global.level.add_child(broken)
