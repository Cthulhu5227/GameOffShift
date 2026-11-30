extends Control

## Lays out CardViews in a fan along the bottom of the screen. It only handles display;
## ui.gd does everything else.

signal card_played(data: CardData)

const CARD_SCENE = preload("res://cards/card_view.tscn")

@export var card_spacing = 95.0 ## gap between card origins when there's room
@export var max_width = 700.0 ## the fan never gets wider than this
@export var fan_degrees = 4.0 ## tilt per card away from the middle
@export var arc_drop = 4.0 ## how much outer cards sink, per step squared
@export var bottom_margin = 12.0
@export var hover_lift = 50.0
@export var hover_scale = 1.15
@export var card_scale = 1.0 ## shrinks every card in this hand (e.g. the played pile)
@export var card_scene: PackedScene ## a CardView variant to use instead of the default

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE #let clicks through to the map
	resized.connect(_layout)

## `index` puts the card at that slot in the fan (-1 = the right end).
func add_card(data: CardData, index := -1) -> CardView:
	if data==null:
		return
	var view: CardView = (card_scene if card_scene else CARD_SCENE).instantiate()
	view.setup(data)
	view.hover_lift = hover_lift
	view.hover_scale = hover_scale
	view.scale = Vector2.ONE * card_scale
	view.played.connect(_on_card_played)
	add_child(view)
	if index >= 0:
		move_child(view, index)
	view.position = Vector2(size.x +40, size.y -view.size.y)##from the right
	_layout()
	return view

func get_cards() -> Array[CardView]:
	var out: Array[CardView] =[]
	for c in get_children():
		if c is CardView and not c.is_queued_for_deletion():
			out.append(c)
	return out

func _on_card_played(view: CardView) -> void:
	view.queue_free()
	card_played.emit(view.data)
	_layout()

func _layout() -> void:
	var cards = get_cards()
	var n = cards.size()
	if n == 0:
		return
	var spacing = minf(card_spacing, max_width / maxf(n -1, 1))
	for i in n:
		var view = cards[i]
		var offset =i - (n -1)/ 2.0
		# Cards scale around their centre, so push them down to keep their bottoms on the edge.
		var shrink = view.size.y * (1.0 - card_scale) / 2.0
		var pos = Vector2(
			size.x / 2.0 + offset * spacing -view.size.x / 2.0,
			size.y - view.size.y-bottom_margin + shrink + offset * offset * arc_drop)
		view.move_home(pos, deg_to_rad(offset* fan_degrees))
