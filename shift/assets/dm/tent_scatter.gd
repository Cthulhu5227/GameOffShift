@tool
extends MultiMeshInstance3D

@export var tentacle_mesh: Mesh
@export var count := 5
@export var core_radius := 1.2
@export var bury_depth := 0.4
@export var scale_range := Vector2(0.7, 1.3)
@export var rng_seed := 1
## The direction the tentacle points in its own mesh, root to tip.
## Modelled along Blender +Y = (0, 0, -1). Modelled pointing up in Blender = (0, 1, 0).
@export var tentacle_axis := Vector3(0, 0, -1)
@export_tool_button("Regenerate") var regenerate_btn = _build

func _ready() -> void:
	_build()

func _build() -> void:
	if tentacle_mesh == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = tentacle_mesh
	mm.instance_count = count
	var axis := tentacle_axis.normalized()
	for i in count:
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
		var align := Basis(Quaternion(axis, dir))
		var twist := Basis(dir, rng.randf() * TAU)
		var s := rng.randf_range(scale_range.x, scale_range.y)
		var b := twist * align * Basis.from_scale(Vector3.ONE * s)
		var pos := dir * (core_radius - bury_depth)
		mm.set_instance_transform(i, Transform3D(b, pos))
		mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), 0.0, 0.0))
	multimesh = mm
