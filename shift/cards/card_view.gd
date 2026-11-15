class_name CardView
extends Control

## One card in the hand.

signal played(view: CardView)

const BURN_SHADER := preload("res://cards/shaders/card_burn.gdshader")

@onready var visual: Control = %Visual
@onready var panel: Panel = $Visual/Panel
@onready var full_art: TextureRect = %FullArt
@onready var outline: Panel = %Outline
@onready var glow: ColorRect = %Glow

static var _burn_noise: Texture2D # made once, shared by every burning card

var data: CardData
var _hovered := false
var _dragging := false
var _home_tween: Tween
var _hover_tween: Tween
var hover_lift := 50.0
var hover_scale := 1.15
var _outline_style: StyleBoxFlat
var _glow_mat: ShaderMaterial
var _highlight_tween: Tween

func setup(p_data: CardData) -> CardView:
	data = p_data
	if is_node_ready():
		_refresh()
	return self

func _ready():
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	_outline_style = outline.get_theme_stylebox("panel").duplicate()
	outline.add_theme_stylebox_override("panel", _outline_style)
	_glow_mat = glow.material
	if data:
		_refresh()

func _refresh():
	tooltip_text = data.description
	full_art.texture = data.get_art() # the PNG is the whole card
	# Special cards get a brand-new material: swapping the shader on the old one
	# keeps its uniform values (e.g. the rays' gold glow_color leaks into same-named uniforms).
	if data.glow_shader:
		_glow_mat = ShaderMaterial.new()
		_glow_mat.shader = data.glow_shader
		# A new material stores no uniform values, and the hover tween can't
		# animate from "nothing", so give intensity a starting value.
		_glow_mat.set_shader_parameter("intensity", 0.0)
		glow.material = _glow_mat

## Called by the Hand to slide the card to its slot in the fan.
func move_home(pos: Vector2, rot: float) -> void:
	if _home_tween:
		_home_tween.kill()
	_home_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_home_tween.tween_property(self, "position", pos, 0.3)
	_home_tween.tween_property(self, "rotation", rot, 0.3)

## Called by whatever the card was dropped on.
func play() -> void:
	played.emit(self)

## Tutorial highlight: a soft, pulsing gold outline and glow saying "use this one".
func set_highlight(on: bool) -> void:
	if _highlight_tween:
		_highlight_tween.kill()
		_highlight_tween = null
	if not on:
		_update_hover() # back to the normal (or hovered) look
		return
	_highlight_tween = create_tween().set_loops()
	_highlight_tween.tween_property(_outline_style, "border_color", Color(1, 0.9, 0.5), 0.6)
	_highlight_tween.parallel().tween_property(_glow_mat, "shader_parameter/intensity", 0.6, 0.6)
	_highlight_tween.tween_property(_outline_style, "border_color", Color(0.55, 0.45, 0.2), 0.6)
	_highlight_tween.parallel().tween_property(_glow_mat, "shader_parameter/intensity", 0.15, 0.6)

## Burns the card away with embers, then frees it. Await it to know when it's gone.
## `delay` waits before starting, so several cards can burn one after another.
func burn(duration := 0.9, delay := 0.0) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	tooltip_text = ""
	glow.hide()

	var mat := ShaderMaterial.new()
	mat.shader = BURN_SHADER
	mat.set_shader_parameter("noise_tex", _get_burn_noise())
	mat.set_shader_parameter("noise_offset", Vector2(randf(), randf()))
	mat.set_shader_parameter("card_size", visual.size)
	mat.set_shader_parameter("burn", 0.0)
	for n: CanvasItem in [panel, full_art, outline]:
		n.material = mat
	var embers := _make_embers()

	var t := create_tween()
	t.tween_interval(delay)
	t.tween_callback(func():
		embers.emitting = true
		Sfx.play(self, Sfx.CARD_BURN, -8.0, 0.12))
	t.tween_property(mat, "shader_parameter/burn", 1.0, duration).set_ease(Tween.EASE_IN)
	t.tween_callback(func(): embers.emitting = false)
	t.tween_interval(embers.lifetime) # let the last embers drift off
	await t.finished
	queue_free()

func _make_embers() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.emitting = false
	p.amount = 30
	p.lifetime = 0.9
	p.position = visual.size / 2.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = visual.size / 2.0
	p.direction = Vector2.UP
	p.spread = 35.0
	p.gravity = Vector2(0, -40)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 60.0
	p.scale_amount_min = 1.5
	p.scale_amount_max = 3.5
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	ramp.colors = PackedColorArray([Color(1, 0.85, 0.35), Color(1, 0.4, 0.08, 0.8), Color(0.3, 0.1, 0.05, 0)])
	p.color_ramp = ramp
	visual.add_child(p) # last child, so embers draw over the card
	return p

static func _get_burn_noise() -> Texture2D:
	if _burn_noise == null:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.05
		# Built straight from an Image so it's ready immediately
		# (a NoiseTexture2D generates on a thread and can be blank on the first frame).
		_burn_noise = ImageTexture.create_from_image(noise.get_image(128, 128))
	return _burn_noise

func _set_hovered(on: bool) -> void:
	_hovered = on
	_update_hover()

func _update_hover() -> void:
	var lifted := _hovered and not _dragging
	z_index = 10 if lifted else 0
	if _hover_tween:
		_hover_tween.kill()
	_hover_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_hover_tween.tween_property(visual, "position", Vector2(0, -hover_lift) if lifted else Vector2.ZERO, 0.15)
	_hover_tween.tween_property(visual, "rotation", -rotation if lifted else 0.0, 0.15)
	_hover_tween.tween_property(visual, "scale", Vector2.ONE * (hover_scale if lifted else 1.0), 0.15)
	if _highlight_tween:
		return # the tutorial highlight owns the outline and glow
	_hover_tween.tween_property(_outline_style, "border_color", Color(1, 0.9, 0.5) if lifted else Color(0.15, 0.15, 0.15), 0.15)
	_hover_tween.tween_property(_outline_style, "shadow_size", 12 if lifted else 0, 0.15)
	_hover_tween.tween_property(_glow_mat, "shader_parameter/intensity", 1.0 if lifted else 0.0, 0.2)

func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview: CardView = load(scene_file_path).instantiate()
	preview.setup(data)
	preview.position = -size / 2.0
	preview.modulate.a = 0.9
	var holder := Control.new()
	holder.add_child(preview)
	set_drag_preview(holder)
	_dragging = true
	modulate.a = 0.3
	_update_hover()
	return {"card_view": self}

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and _dragging:
		_dragging = false
		modulate.a = 1.0
		_update_hover()
