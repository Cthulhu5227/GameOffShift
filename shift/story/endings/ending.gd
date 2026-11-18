class_name Ending
extends Cutscene

## An end state for the story. Put an ending scene in a story's beats (usually inside
## a StoryBranch): when it's reached it plays, then the story stops and the game
## returns to the main menu, even if more beats come after it.
## Unlike other cutscenes it doesn't time out: it waits for the player to click.

const FADE_IN := 0.8
const FADE_OUT := 0.5

## Saved to GameState.last_ending, e.g. &"good_ending".
@export var id: StringName
@export var title := "The End"
@export_multiline var text := ""
@export var title_color := Color(0.95, 0.85, 0.45)

@onready var title_label: Label = %Title
@onready var body_label: Label = %Body
@onready var hint: Label = %Hint

var _ready_for_input := false
var _fading := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	GameState.last_ending = id
	title_label.text = title
	title_label.add_theme_color_override("font_color", title_color)
	body_label.text = text

	var content: Control = $Center
	content.modulate.a = 0.0
	hint.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(content, "modulate:a", 1.0, FADE_IN)
	t.tween_interval(1.5)
	t.tween_callback(func(): _ready_for_input = true)
	t.tween_property(hint, "modulate:a", 1.0, 0.4)

## Ignore clicks until the text has had a moment on screen.
func finish() -> void:
	if _done or _fading or not _ready_for_input:
		return
	_fading = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, FADE_OUT)
	await t.finished
	super()
