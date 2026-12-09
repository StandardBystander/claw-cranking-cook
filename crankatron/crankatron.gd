extends CharacterBody3D


const SPEED = 5.0
const EXTENSION_LENGTH = 0.69939
const MAX_CLAW_ANGLE = deg_to_rad(45)

# Maps 0 to the extender being fully retracted and 1 to fully extended
var extension: float:
	get:
		return (EXTENSION_LENGTH + $Camera3D/Base/Extender.position.x) / EXTENSION_LENGTH
	set(value):
		$Camera3D/Base/Extender.position.x = (1 - value) * -EXTENSION_LENGTH

# Maps 0 to the claws being closed and 1 to fully opened
var claw_grip: float:
	get:
		return $Camera3D/Base/Extender/LeftClaw.rotation.y / MAX_CLAW_ANGLE
	set(value):
		$Camera3D/Base/Extender/LeftClaw.rotation.y = value * MAX_CLAW_ANGLE
		$Camera3D/Base/Extender/RightClaw.rotation.y = -value * MAX_CLAW_ANGLE

var claw_object: GrabComponent = null

@onready var grab_sensor: Area3D = $Camera3D/Base/Extender/GrabSensor 


func _physics_process(delta: float) -> void:
	if velocity.length() != 0:
		velocity = velocity.move_toward(Vector3.ZERO, SPEED * delta * 5)
	
	move_and_slide()


func _on_movement_crank_cranked(value: float) -> void:
	velocity.x += -SPEED * value * sin(rotation.y)
	velocity.z += -SPEED * value * cos(rotation.y)
	
	velocity.x = clampf(velocity.x, -SPEED * sin(rotation.y), SPEED * sin(rotation.y))
	velocity.z = clampf(velocity.z, -SPEED * cos(rotation.y), SPEED * cos(rotation.y))


func _on_action_crank_cranked(_value: float) -> void:
	# TODO: This will easily be the most complex crank to implement...
	# What have I gotten myself into??
	pass


func _on_x_rot_crank_cranked(value: float) -> void:
	var camera = $Camera3D
	
	camera.rotation.x += value
	camera.rotation.x = clampf(camera.rotation.x, -PI / 2, PI / 2)


func _on_y_rot_crank_cranked(value: float) -> void:
	rotation.y += value


func _on_extension_crank_cranked(value: float) -> void:
	extension += value
	extension = clampf(extension, 0, 1)


func _on_grip_crank_cranked(value: float) -> void:
	claw_grip += value
	claw_grip = clampf(claw_grip, claw_object.grab_threshold if claw_object != null else 0.0, 1)
	
	# Closing claw while able to grab
	if value < 0 and grab_sensor.has_overlapping_areas():
		var grabbable := (grab_sensor.get_overlapping_areas()[0] as GrabComponent)
		
		# Ensure that the claw wasn't already closed
		if claw_grip < grabbable.grab_threshold and claw_grip - value > grabbable.grab_threshold:
			claw_grip = grabbable.grab_threshold
			grabbable.enter_grab(grab_sensor)
			
			claw_object = grabbable
	# Opening claw while holding an object
	elif claw_object != null and claw_grip > claw_object.grab_threshold + 0.1: # Hardcoded leeway
		claw_object.exit_grab(grab_sensor)
		
		claw_object = null
