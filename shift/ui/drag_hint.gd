class_name DragHint
extends Control

## Tutorial animation, on a loop: a pointer presses on a card in the hand, picks up a
## ghost copy of it, carries it to the drop spot and lets go. Positions are global.
## Free it (queue_free) to stop.

const CARD_SIZE := Vector2(110, 160)
const POINTER_RADIUS := 13.0
const GOLD := Color(1.0, 0.9, 0.5)

var _art: Texture2D
var _from: Vector2 # centre of the card in the hand
var _to: Vector2 # centre of the drop spot
var _card: TextureRect
var _pointer: Control

func setup(art: Texture2D, from: Vector2, to: Vector2) -> DragHint:
	_art = art
	_from = from
	_to = to
	return self

func _ready() -> void:
	top_level = true # position is in screen space, not the parent's
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = 100 # above the hand and the popup
	size = CARD_SIZE
	pivot_offset = CARD_SIZE / 2.0

	_card = TextureRect.new()
	_card.texture = _art
	_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_card.size = CARD_SIZE
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)

	_pointer = Control.new()
	_pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pointer.position = CARD_SIZE * Vector2(0.5, 0.45)
	_pointer.draw.connect(_draw_pointer)
	add_child(_pointer) # after the card, so it draws on top

	_play_loop()

func _draw_pointer() -> void:
	_pointer.draw_circle(Vector2.ZERO, POINTER_RADIUS + 3.0, Color(0, 0, 0, 0.45))
	_pointer.draw_circle(Vector2.ZERO, POINTER_RADIUS, Color(1, 1, 1, 0.9))
	_pointer.draw_arc(Vector2.ZERO, POINTER_RADIUS, 0.0, TAU, 32, GOLD, 2.5, true)

func _play_loop() -> void:
	var start := _from - CARD_SIZE / 2.0
	var end := _to - CARD_SIZE / 2.0
	var t := create_tween().set_loops()
	# Reset: sitting on the hand card, invisible
	t.tween_callback(func():
		position = start
		scale = Vector2.ONE
		modulate.a = 0.0
		_card.modulate.a = 0.0
		_pointer.scale = Vector2.ONE)
	# Pointer appears over the card and presses down ("grab")
	t.tween_property(self, "modulate:a", 1.0, 0.25)
	t.tween_property(_pointer, "scale", Vector2.ONE * 0.75, 0.15)
	# Ghost card lifts out of the hand
	t.tween_property(_card, "modulate:a", 0.8, 0.15)
	t.parallel().tween_property(self, "scale", Vector2.ONE * 1.1, 0.15)
	# Carry it to the fate
	t.tween_property(self, "position", end, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Let go: pointer releases, ghost shrinks and fades into the drop spot
	t.tween_property(_pointer, "scale", Vector2.ONE, 0.12)
	t.tween_property(self, "scale", Vector2.ONE * 0.85, 0.3)
	t.parallel().tween_property(self, "modulate:a", 0.0, 0.3)
	t.tween_interval(0.5)
