extends CharacterBody3D

## Simple top-down walker for cutscenes. WASD or arrow keys.

const SPEED := 5.0
const TURN_SPEED := 12.0

@onready var body: Node3D = $Body

func _physics_process(delta: float) -> void:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	input += Vector2(_key(KEY_D) - _key(KEY_A), _key(KEY_S) - _key(KEY_W))
	input = input.limit_length(1.0)
	var dir := Vector3(input.x, 0.0, input.y)

	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

	# Turn the body to face where we're walking (forward is -Z).
	if dir.length() > 0.1:
		var target := atan2(-dir.x, -dir.z)
		body.rotation.y = lerp_angle(body.rotation.y, target, 1.0 - exp(-TURN_SPEED * delta))

func _key(key: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(key) else 0.0
