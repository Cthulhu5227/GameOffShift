class_name WalkCutscene
extends Cutscene

## Baseline for walk-around cutscenes: a flat 3D area the player can move around in.
## Runs in its own little 3D world (the SubViewport), separate from the map.
## Finishes when the player walks into the Exit area, instead of on a timer or click.

const CAMERA_OFFSET := Vector3(0, 6, 8) # where the camera sits relative to the player
const CAMERA_FOLLOW := 8.0 # higher = camera catches up faster

@onready var player: CharacterBody3D = %Player
@onready var camera: Camera3D = %Camera
@onready var exit_area: Area3D = %Exit

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP # block clicks reaching the map underneath
	exit_area.body_entered.connect(_on_exit_body_entered)
	_follow(1.0) # start with the camera already in place

func _process(delta: float) -> void:
	_follow(1.0 - exp(-CAMERA_FOLLOW * delta))

func _follow(weight: float) -> void:
	camera.global_position = camera.global_position.lerp(player.global_position + CAMERA_OFFSET, weight)
	camera.look_at(player.global_position + Vector3.UP * 0.5)

func _on_exit_body_entered(body: Node3D) -> void:
	if body == player:
		finish()

# Walking scenes shouldn't be skipped by clicking or pressing Space/Enter.
func _gui_input(_event: InputEvent) -> void:
	pass

func _unhandled_input(_event: InputEvent) -> void:
	pass
