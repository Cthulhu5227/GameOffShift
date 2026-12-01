class_name CardPicker
extends Control

## Full-screen "choose your cards for today" screen, shown at the start of a shift.
## Click cards to select or deselect them; once exactly `pick_count` are selected,
## the Start button unlocks. Await `chosen` to get the picked cards.

signal chosen(cards: Array)

const CARD_SIZE := Vector2(110, 160)
const MAX_COLUMNS := 9
const GOLD := Color(1.0, 0.9, 0.5)
const BACKGROUND := Color(0.03, 0.025, 0.1, 1)

var _options: Array[CardData] = []
var _pick_count := 0
var _required: Array[CardData] = [] # tutorial: must be picked; they pulse until they are
var _hint := ""
var _selected: Array[CardData] = []
var _slots := {} # CardData -> slot Control
var _pulses := {} # CardData -> looping Tween on its border
var _counter: Label
var _start: Button

## `required`: cards that must be picked (tutorials). Other cards can only fill
## whatever slots are left over, so with as many required cards as slots, the rest are locked.
## `hint`: optional note shown under the title (BBCode allowed).
func setup(options: Array[CardData], pick_count: int, required: Array[CardData] = [], hint := "") -> CardPicker:
	_options = options
	_pick_count = pick_count
	_required = required
	_hint = hint
	return self

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP # nothing behind can be clicked

	var bg := ColorRect.new()
	bg.color = BACKGROUND
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	center.add_child(box)

	var title := Label.new()
	title.theme_type_variation = &"HeaderLabel"
	title.text = "Choose %d card%s to take with you" % [_pick_count, "" if _pick_count == 1 else "s"]
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	if _hint != "":
		var hint := RichTextLabel.new()
		hint.bbcode_enabled = true
		hint.fit_content = true
		hint.scroll_active = false
		hint.custom_minimum_size = Vector2(700, 0)
		hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hint.text = _hint
		box.add_child(hint)

	_counter = Label.new()
	_counter.theme_type_variation = &"MutedLabel"
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_counter)

	var grid := GridContainer.new()
	grid.columns = mini(_options.size(), MAX_COLUMNS)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 16)
	box.add_child(grid)
	for card in _options:
		var slot := _make_slot(card)
		_slots[card] = slot
		grid.add_child(slot)

	_start = Button.new()
	_start.text = "Start shift"
	_start.custom_minimum_size = Vector2(240, 50)
	_start.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_start.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_start.pressed.connect(_on_start)
	box.add_child(_start)

	_refresh()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.3)

func _make_slot(card: CardData) -> Control:
	var slot := Control.new()
	slot.custom_minimum_size = CARD_SIZE
	slot.pivot_offset = CARD_SIZE / 2.0
	slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slot.tooltip_text = _describe(card)

	var art := TextureRect.new()
	art.texture = card.get_art()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	slot.add_child(art)

	var border := Panel.new()
	border.name = "Border"
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	style.border_color = GOLD
	style.shadow_color = Color(GOLD, 0.5)
	style.shadow_size = 10
	border.add_theme_stylebox_override("panel", style)
	slot.add_child(border)

	slot.gui_input.connect(_on_slot_input.bind(card))
	slot.mouse_entered.connect(_hover.bind(slot, true))
	slot.mouse_exited.connect(_hover.bind(slot, false))
	return slot

func _describe(card: CardData) -> String:
	var parts := PackedStringArray()
	for t in CardData.TRAITS:
		var v: int = card.get(t)
		if v > 0:
			parts.append("%s %d" % [String(t).capitalize(), v])
	return "%s\n%s" % [card.display_name, " · ".join(parts)]

func _hover(slot: Control, on: bool) -> void:
	create_tween().tween_property(slot, "scale", Vector2.ONE * (1.06 if on else 1.0), 0.12)

func _on_slot_input(event: InputEvent, card: CardData) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if card in _selected:
			_selected.erase(card)
		elif _can_pick(card):
			_selected.append(card)
		_refresh()

## Free slots go to required cards first; other cards only get what's left.
func _can_pick(card: CardData) -> bool:
	if _selected.size() >= _pick_count:
		return false
	if card in _required:
		return true
	var required_left := 0
	for r in _required:
		if r not in _selected:
			required_left += 1
	return _selected.size() + required_left < _pick_count

func _refresh() -> void:
	var full := _selected.size() >= _pick_count
	var all_required := true
	for card: CardData in _slots:
		var slot: Control = _slots[card]
		var picked := card in _selected
		var border: Control = slot.get_node("Border")
		var waiting := card in _required and not picked # tutorial: "take this one"
		border.visible = picked or waiting
		_set_pulse(card, border, waiting)
		if waiting:
			all_required = false
		var usable := picked or _can_pick(card)
		# Dim cards that can't be picked right now so the choice reads clearly.
		slot.modulate = Color(1, 1, 1) if usable else Color(0.45, 0.45, 0.45)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if usable else Control.CURSOR_ARROW
	_counter.text = "Selected %d / %d" % [_selected.size(), _pick_count]
	_start.disabled = not (full and all_required)

func _set_pulse(card: CardData, border: Control, on: bool) -> void:
	if on and not _pulses.has(card):
		var t := create_tween().set_loops()
		t.tween_property(border, "modulate:a", 0.25, 0.6)
		t.tween_property(border, "modulate:a", 1.0, 0.6)
		_pulses[card] = t
	elif not on and _pulses.has(card):
		_pulses[card].kill()
		_pulses.erase(card)
		border.modulate.a = 1.0

func _on_start() -> void:
	_start.disabled = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.25)
	await t.finished
	chosen.emit(_selected.duplicate())
