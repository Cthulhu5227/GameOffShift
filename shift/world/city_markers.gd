class_name CityMarkers
extends Node3D

@export var grid: GridMap
@export var item_names: PackedStringArray = ["shop", "shop_stairwell", "SkyScraper", "small_building_roof"]
@export var marker_scale := 4.0
@export var height_above_roof := 2.0
## Only pick buildings within this many metres of where the camera is looking, so new
## markers land on screen. If none are free in range, the nearest free building is used.
@export var spawn_radius := 30.0

var _taken := {}
var _item_ids := {}


func _ready() -> void:
	if grid == null:
		for n in [^"../Buildings", ^"../GridMap"]:
			grid = get_node_or_null(n) as GridMap
			if grid:
				break
	if grid == null or grid.mesh_library == null:
		push_warning("CityMarkers: no GridMap with a MeshLibrary; markers will appear where the camera looks.")
		grid = null
		return
	for id in grid.mesh_library.get_item_list():
		if grid.mesh_library.get_item_name(id) in item_names:
			_item_ids[id] = true
	if _item_ids.is_empty():
		push_warning("CityMarkers: none of %s are in the MeshLibrary." % [item_names])


## Called by ui.gd for each new marker, after it has been added as a child.
func place(marker: Node3D) -> void:
	marker.scale = Vector3.ONE * marker_scale
	var cell = _pick_free_cell()
	var base: Vector3
	if cell == null:
		var director := get_node_or_null(^"/root/EldritchDirector")
		base = (director.focus if director else Vector3.ZERO) + Vector3.UP * (height_above_roof + 10.0)
	else:
		_taken[cell] = marker
		marker.tree_exiting.connect(func(): _taken.erase(cell))
		base = _roof_point(cell) + Vector3.UP * height_above_roof
	marker.set_meta("base_position", base)
	marker.global_position = _bent(base)


func _process(_delta: float) -> void:
	# The world curve moves with the camera, so re-bend every frame.
	for marker in get_children():
		if marker.has_meta("base_position"):
			marker.global_position = _bent(marker.get_meta("base_position"))


func _pick_free_cell():
	if grid == null:
		return null
	var director := get_node_or_null(^"/root/EldritchDirector")
	var focus: Vector3 = director.focus if director else Vector3.ZERO
	var in_range: Array[Vector3i] = []
	var nearest = null
	var nearest_dist := INF
	for cell in grid.get_used_cells():
		if not _item_ids.has(grid.get_cell_item(cell)) or _taken.has(cell):
			continue
		var p := grid.to_global(grid.map_to_local(cell))
		var dist := Vector2(p.x - focus.x, p.z - focus.z).length()
		if dist <= spawn_radius:
			in_range.append(cell)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest = cell
	return in_range.pick_random() if not in_range.is_empty() else nearest


#World-space point on top of the mesh in this cell.
func _roof_point(cell: Vector3i) -> Vector3:
	var local := grid.map_to_local(cell)
	var item := grid.get_cell_item(cell)
	if item != GridMap.INVALID_CELL_ITEM:
		var lib := grid.mesh_library
		var aabb := lib.get_item_mesh_transform(item) * lib.get_item_mesh(item).get_aabb()
		local.y += aabb.end.y
	return grid.to_global(local)


func _bent(p: Vector3) -> Vector3:
	var director := get_node_or_null(^"/root/EldritchDirector")
	return director.bend(p) if director else p
