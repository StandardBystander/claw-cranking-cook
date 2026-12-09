extends CharacterBody3D


const SPEED := 3.0
const SLOWDOWN_SECS := 0.2
const MOVEMENT_SENSITIVITY = 0.0005

const EXTENSION_LENGTH := 0.69939
const MAX_CLAW_ANGLE := deg_to_rad(45)
const CLAW_USE_THRESHOLD := 0.04

# Maps 0 to the extender being fully retracted and 1 to fully extended
var extension: float:
	get:
		return (EXTENSION_LENGTH + extender.position.x) / EXTENSION_LENGTH
	set(value):
		extender.position.x = (1 - value) * -EXTENSION_LENGTH

# Maps 0 to the claws being closed and 1 to fully opened
var claw_grip: float:
	get:
		return clampf((extender.get_child(1).rotation.y) / MAX_CLAW_ANGLE, 0, 1)
	set(value):
		value = clampf(value, 0, 1)
		
		extender.get_child(1).rotation.y = value * MAX_CLAW_ANGLE
		extender.get_child(2).rotation.y = -value * MAX_CLAW_ANGLE - PI

var claw_object: GrabComponent = null
var requested_distance: float

@onready var extender := $Camera3D/Base/Extender
@onready var grab_sensor: Area3D = $Camera3D/Base/Extender/GrabSensor 


func _physics_process(delta: float) -> void:
	if requested_distance != 0:
		velocity.x += SPEED * sin(rotation.y) * requested_distance
		velocity.z += SPEED * cos(rotation.y) * requested_distance
		
		velocity.x = clampf(velocity.x, -SPEED * abs(sin(rotation.y)), SPEED * abs(sin(rotation.y)))
		velocity.z = clampf(velocity.z, -SPEED * abs(cos(rotation.y)), SPEED * abs(cos(rotation.y)))
	
	elif velocity.length() != 0:
		velocity = velocity.move_toward(Vector3.ZERO, SPEED * delta / SLOWDOWN_SECS)
	
	move_and_slide()
	
	var travelled_distance = get_position_delta().length()
	requested_distance = move_toward(requested_distance, 0, travelled_distance)
	
	# Decay requested distance if stuck or otherwise not moving
	if travelled_distance == 0:
		requested_distance = move_toward(requested_distance, 0, SPEED * delta / SLOWDOWN_SECS)


func _on_movement_crank_cranked(value: float) -> void:
	requested_distance += value if abs(value) > MOVEMENT_SENSITIVITY else 0.0


func _on_claw_rot_crank_cranked(value: float) -> void:
	# I REALLY overthought this crank's function initially...
	if extension > CLAW_USE_THRESHOLD:
		extender.rotation.x += value


func _on_y_rot_crank_cranked(value: float) -> void:
	rotation.y += value


func _on_x_rot_crank_cranked(value: float) -> void:
	var camera = $Camera3D
	
	camera.rotation.x += value
	camera.rotation.x = clampf(camera.rotation.x, -PI / 2, PI / 2)


func _on_extension_crank_cranked(value: float) -> void:
	if claw_object != null and extension + value < CLAW_USE_THRESHOLD:
		return
	
	extension += value
	extension = clampf(extension, 0, 1)
	
	if claw_object == null and extension < CLAW_USE_THRESHOLD:
		claw_grip = min(claw_grip, (extension + 0.001) / CLAW_USE_THRESHOLD)


func _on_grip_crank_cranked(value: float) -> void:
	claw_grip += value
	claw_grip = clampf(
		claw_grip, 
		claw_object.grab_threshold if claw_object != null else 0.0, 
		(extension + 0.001) / CLAW_USE_THRESHOLD if extension < CLAW_USE_THRESHOLD else 1.0
	)
	
	# Closing claw while able to grab
	if value < 0 and grab_sensor.has_overlapping_areas() and claw_object == null:
		# Why is this an edge case I need to consider???
		if len(grab_sensor.get_overlapping_areas()) == 0:
			return
		
		var grabbable := (grab_sensor.get_overlapping_areas()[0] as GrabComponent)
		
		if not grabbable.can_grab:
			return
		
		# Ensure that the claw wasn't already closed
		if claw_grip < grabbable.grab_threshold and claw_grip - value > grabbable.grab_threshold:
			claw_grip = grabbable.grab_threshold
			grabbable.enter_grab(grab_sensor)
			
			claw_object = grabbable
	# Opening claw while holding an object
	elif claw_object != null and claw_grip > claw_object.grab_threshold + 0.1: # Hardcoded leeway
		claw_object.exit_grab(grab_sensor)
		
		claw_object = null
