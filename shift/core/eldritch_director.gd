extends Node

var intensity := 0.0
var focus := Vector3.ZERO     # set by the camera rig
var world_curve := 0.002      # keep equal to the shader global
var _tween: Tween

func _ready() -> void:
	RenderingServer.global_shader_parameter_set("eldritch", 0.0)
	RenderingServer.global_shader_parameter_set("world_curve", world_curve)

func set_intensity(target: float, seconds := 2.0) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_apply, intensity, target, seconds)

func _apply(v: float) -> void:
	intensity = v
	RenderingServer.global_shader_parameter_set("eldritch", v)

# The same bend as curve_world, so UI icons stay pinned to bent buildings.
func bend(p: Vector3) -> Vector3:
	var d := Vector2(p.x - focus.x, p.z - focus.z)
	p.y -= d.length_squared() * world_curve * (1.0 + intensity)
	return p
