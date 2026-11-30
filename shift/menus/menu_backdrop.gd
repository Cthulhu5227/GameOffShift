extends Node3D
## The city at night behind the main menu: a slow, swaying camera looks across the
## rooftops at the eldritch monster rising beyond the far edge.

@export var sway_degrees := 25.0 ## how far the camera swings left/right
@export var sway_period := 40.0 ## seconds for one full swing
@export var camera_height := 22.0
@export var camera_back := 0.75 ## camera distance from the centre, as a fraction of the city's radius
@export var monster_scale := 18.0
@export var monster_height := 28.0
@export var monster_beyond := 0.25 ## how far past the far edge, as a fraction of the city's radius
@export var monster_side := 0.45 ## shifts it right of centre, so the menu wheel on the left doesn't hide it
@export var eldritch := 0.25 ## a little of the eldritch shader effect, for mood

@onready var ground: GridMap = $Ground
@onready var cam: Camera3D = $Camera3D
@onready var monster: Node3D = $Monster

var _centre := Vector3.ZERO
var _radius := 100.0
var _time := 0.0

func _ready() -> void:
	var cells := ground.get_used_cells()
	if not cells.is_empty():
		var lo := Vector2(cells[0].x, cells[0].z)
		var hi := lo
		for c in cells:
			lo = lo.min(Vector2(c.x, c.z))
			hi = hi.max(Vector2(c.x, c.z))
		var cell := ground.cell_size
		var mid := (lo + hi + Vector2.ONE) / 2.0
		_centre = Vector3(mid.x * cell.x, 0.0, mid.y * cell.z)
		_radius = maxf((hi.x - lo.x + 1) * cell.x, (hi.y - lo.y + 1) * cell.z) / 2.0

	# The monster sits beyond the far (-Z) edge, turned to face the city.
	monster.transform = Transform3D(
		Basis(Vector3.UP, deg_to_rad(95.0)).scaled(Vector3.ONE * monster_scale),
		_centre + Vector3(_radius * monster_side, monster_height, -_radius * (1.0 + monster_beyond)))

	RenderingServer.global_shader_parameter_set("eldritch", eldritch)
	_place_camera()

func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set("eldritch", 0.0)

func _process(delta: float) -> void:
	_time += delta
	_place_camera()

func _place_camera() -> void:
	var a := deg_to_rad(sway_degrees) * sin(_time * TAU / sway_period)
	var back := Vector3(sin(a), 0.0, cos(a)) * _radius * camera_back
	cam.position = _centre + back + Vector3.UP * camera_height
	# The world bends away from this point, so the far side drops like a horizon.
	RenderingServer.global_shader_parameter_set("focus_pos", _centre + back)
	cam.look_at(_centre + Vector3(0.0, monster_height * 0.35, -_radius))
