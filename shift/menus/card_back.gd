class_name CardBack
extends Control
## The face-down side of a menu card: navy with a gold border, a pentagram in a
## ring, and the menu option's name. Drawn in code, so it needs no art.

const BG := Color(0.114, 0.114, 0.282)
const GOLD := Color(0.9, 0.83, 0.47)
const GOLD_DIM := Color(0.9, 0.83, 0.47, 0.45)
const TEXT := Color(0.94, 0.91, 0.83)

var title := ""
var numeral := ""

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = BG
	box.set_corner_radius_all(8)
	box.set_border_width_all(2)
	box.border_color = GOLD
	draw_style_box(box, Rect2(Vector2.ZERO, size))
	# Inner hairline border
	draw_rect(Rect2(Vector2(7, 7), size - Vector2(14, 14)), GOLD_DIM, false, 1.0)

	var font := get_theme_default_font()
	# Numeral at the top, like the real cards
	if numeral != "":
		_centred_text(font, numeral, 30.0, 16, GOLD)

	# Pentagram in a ring
	var centre := Vector2(size.x / 2.0, size.y * 0.45)
	var r := size.x * 0.3
	draw_arc(centre, r, 0.0, TAU, 48, GOLD, 1.5, true)
	var star := PackedVector2Array()
	for i in 6:
		star.append(centre + FateMath.corner((i * 2) % 5) * r)
	draw_polyline(star, GOLD_DIM, 1.5, true)

	# The option's name across the bottom
	_centred_text(font, title, size.y - 18.0, 22, TEXT)

func _centred_text(font: Font, text: String, baseline: float, font_size: int, colour: Color) -> void:
	draw_string(font, Vector2(0.0, baseline), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, font_size, colour)
