extends CharacterBody3D


const SPEED = 5.0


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
	rotation.x += value
	rotation.x = clampf(rotation.x, -PI / 4, PI / 4)


func _on_y_rot_crank_cranked(value: float) -> void:
	rotation.y += value
