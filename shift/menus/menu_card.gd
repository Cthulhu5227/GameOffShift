class_name MenuCard
extends CardView
## A main-menu option as a tarot card. It lies face-down showing the option's name,
## turns face-up on hover, and is clicked instead of dragged.

signal hovered(card: MenuCard, on: bool)
signal chosen(card: MenuCard)

const FLIP_TIME := 0.09 # each half of the flip

var option: StringName
var _back: CardBack
var _flip: Control # holds both faces, squashed sideways to flip
var _flip_tween: Tween
var _face_up := false
var _locked := false

## Call after the Hand has added the card. `title` and `numeral` are printed on the back.
func setup_menu(p_option: StringName, title: String, numeral := "") -> MenuCard:
	option = p_option
	_back.title = title
	_back.numeral = numeral
	_back.queue_redraw()
	return self

func _ready() -> void:
	super()
	tooltip_text = ""
	# Put the card's faces in a container we can squash, so hover (which moves
	# and scales Visual) and the flip don't fight over the same node.
	_flip = Control.new()
	_flip.name = "Flip"
	_flip.mouse_filter = MOUSE_FILTER_IGNORE
	_flip.set_anchors_preset(PRESET_FULL_RECT)
	_flip.pivot_offset = size / 2.0
	visual.add_child(_flip)
	visual.move_child(_flip, glow.get_index() + 1)
	for n: Control in [panel, full_art, outline]:
		n.reparent(_flip, false)
	_back = CardBack.new()
	_back.set_anchors_preset(PRESET_FULL_RECT)
	_flip.add_child(_back)
	_flip.move_child(_back, full_art.get_index() + 1)
	_show_face(false)

func _refresh() -> void:
	super()
	tooltip_text = ""

func _show_face(up: bool) -> void:
	_face_up = up
	_back.visible = not up
	full_art.visible = up
	glow.visible = up # the special-card glow belongs to the face

func flip(up: bool) -> void:
	if up == _face_up and not _flip_tween:
		return
	if _flip_tween:
		_flip_tween.kill()
	_flip_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_flip_tween.tween_property(_flip, "scale:x", 0.0, FLIP_TIME).set_ease(Tween.EASE_IN)
	_flip_tween.tween_callback(_show_face.bind(up))
	_flip_tween.tween_property(_flip, "scale:x", 1.0, FLIP_TIME).set_ease(Tween.EASE_OUT)
	_flip_tween.tween_callback(func(): _flip_tween = null)

## Stops reacting to the mouse (once a choice is made).
func lock() -> void:
	_locked = true
	mouse_filter = MOUSE_FILTER_IGNORE

func _set_hovered(on: bool) -> void:
	if _locked:
		return
	super(on)
	flip(on)
	hovered.emit(self, on)

func _gui_input(event: InputEvent) -> void:
	if _locked:
		return
	var mb := event as InputEventMouseButton
	if mb and mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
		accept_event()
		chosen.emit(self)

func _get_drag_data(_at_position: Vector2) -> Variant:
	return null # menu cards are clicked, not dragged
