class_name CameraRig
extends Node3D
## Top-down camera rig for the city. The rig sits on the ground at the point the
## player is looking at; the Camera3D child hangs above and behind it.

@export var pan_speed := 30.0
@export var zoom_min := 25.0
@export var zoom_max := 70.0
@export var zoom_step := 0.1
@export var zoom_smoothing := 10.0
@export var ground_y := 0.0
@export var bounds_grid: GridMap
@export var bounds_margin := 4.0

@onready var cam: Camera3D = $Camera3D

var _offset_dir: Vector3
var _distance: float 
var _target_distance: float
var _default_distance: float
var _bounds := Rect2()
var _dragging := false
var _drag_anchor := Vector3.ZERO 

func _ready() -> void:
	_distance = cam.position.length()
	_target_distance = _distance
	_default_distance = _distance
	_offset_dir = cam.position / _distance
	cam.look_at(global_position)

	if bounds_grid:
		_bounds = _grid_bounds(bounds_grid).grow(bounds_margin)


func _process(delta: float) -> void:
	var input := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	input += Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	input = input.limit_length(1.0)
	var zoom_scale := _distance / _default_distance
	position += Vector3(input.x, 0.0, input.y) * pan_speed * zoom_scale * delta

	if _dragging and not (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_MIDDLE)):
		_dragging = false
	if _dragging:
		var hit = _mouse_ground_hit()
		if hit != null:
			position += _drag_anchor - hit

	_distance = lerp(_distance, _target_distance, 1.0 - exp(-zoom_smoothing * delta))
	cam.position = _offset_dir * _distance

	_clamp_to_bounds()
	_publish()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					_target_distance = clampf(_target_distance * (1.0 - zoom_step), zoom_min, zoom_max)
			MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					_target_distance = clampf(_target_distance * (1.0 + zoom_step), zoom_min, zoom_max)
			MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
				if event.pressed:
					var hit = _mouse_ground_hit()
					_dragging = hit != null
					if _dragging:
						_drag_anchor = hit
				else:
					_dragging = false

func _publish() -> void:
	var director := get_node_or_null(^"/root/EldritchDirector")
	if director:
		director.focus = global_position
	RenderingServer.global_shader_parameter_set("focus_pos", global_position)
	var hit = _mouse_ground_hit()
	if hit != null:
		RenderingServer.global_shader_parameter_set("cursor_pos", hit)


func _mouse_ground_hit():
	var mouse := get_viewport().get_mouse_position()
	return Plane(Vector3.UP, ground_y).intersects_ray(
		cam.project_ray_origin(mouse), cam.project_ray_normal(mouse))


func _clamp_to_bounds() -> void:
	if _bounds.size == Vector2.ZERO:
		return
	position.x = clampf(position.x, _bounds.position.x, _bounds.end.x)
	position.z = clampf(position.z, _bounds.position.y, _bounds.end.y)


static func _grid_bounds(grid: GridMap) -> Rect2:
	var cells := grid.get_used_cells()
	if cells.is_empty():
		return Rect2()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for c in cells:
		var p := grid.to_global(grid.map_to_local(c))
		lo = lo.min(Vector2(p.x, p.z))
		hi = hi.max(Vector2(p.x, p.z))
	var half := Vector2(grid.cell_size.x, grid.cell_size.z) * 0.5
	return Rect2(lo - half, hi - lo + half * 2.0)
