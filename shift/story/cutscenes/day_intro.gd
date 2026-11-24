class_name DayIntro
extends Cutscene

const LETTER_DELAY := 0.12
const LETTER_FADE := 0.4
const CLOCK_TICKS := 3
const TICK_SECONDS := 0.45
const FADE_IN := 0.4
const FADE_OUT := 0.3

@onready var day_label: RichTextLabel = %Day
@onready var clock: Label = %Clock
@onready var shift_start: Label = %ShiftStart
@onready var memo: Label = %Memo
@onready var hint: Label = %Hint

## Glitched intro (ShiftData.glitched_intro): how often the text re-scrambles,
## how many letters are garbled at a time, and what they turn into.
const GLITCH_INTERVAL := 0.07
const GLITCH_AMOUNT := 0.35
const GLITCH_CHARS := "#%&@$?!*/\\<>[]{}~^=+0123456789XIVL"

var _shift: ShiftData
var _sequence: Tween
var _fading := false
var _glitch_name := ""
var _glitch_timer := 0.0

func setup(shift: ShiftData) -> DayIntro:
	_shift = shift
	return self

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

	var letters := PackedStringArray()
	for c in _shift.display_name.to_upper():
		letters.append(c)
	var spaced := " ".join(letters)
	if _shift.glitched_intro:
		_glitch_name = spaced
		_glitch() # _process keeps it scrambling
	else:
		day_label.install_effect(RichTextFadeIn.new())
		day_label.text = "[center][fadein delay=%s fade=%s]%s[/fadein][/center]" % [LETTER_DELAY, LETTER_FADE, spaced]

	var start := _shift.start_hour * 60 + _shift.start_minute
	clock.text = _clock_text(start - CLOCK_TICKS)
	memo.text = _shift.intro_text
	for c: Control in [clock, shift_start, memo, hint]:
		c.modulate.a = 0.0

	# Background is solid from the first frame so the map never shows through;
	# only the text fades in. (The whole card fades out at the end to reveal the map.)
	var content: Control = $Center
	content.modulate.a = 0.0
	create_tween().tween_property(content, "modulate:a", 1.0, FADE_IN)

	var t := create_tween()
	_sequence = t
	t.tween_interval(spaced.length() * LETTER_DELAY + LETTER_FADE)
	t.tween_property(clock, "modulate:a", 1.0, 0.4)
	if _shift.glitched_intro:
		t.tween_interval(TICK_SECONDS * CLOCK_TICKS) # the clock just scrambles instead of ticking
	else:
		for m in range(start - CLOCK_TICKS + 1, start + 1):
			t.tween_interval(TICK_SECONDS)
			t.tween_callback(_set_clock.bind(m))
	t.tween_property(shift_start, "modulate:a", 1.0, 0.25)
	if memo.text != "":
		t.tween_interval(0.3)
		t.tween_property(memo, "modulate:a", 1.0, 0.5)
	t.tween_property(hint, "modulate:a", 1.0, 0.4)
	t.tween_interval(2.0 + memo.text.length() * 0.04) 
	t.tween_callback(finish)

func _process(delta: float) -> void:
	if _glitch_name == "":
		return
	_glitch_timer += delta
	if _glitch_timer >= GLITCH_INTERVAL:
		_glitch_timer = 0.0
		_glitch()

## Re-scrambles the day name and the clock.
func _glitch() -> void:
	var out := ""
	for c in _glitch_name:
		if c != " " and randf() < GLITCH_AMOUNT:
			out += GLITCH_CHARS[randi() % GLITCH_CHARS.length()]
		else:
			out += c
	day_label.text = "[center]%s[/center]" % out
	clock.text = "=== %d%d:%d%d %s ===" % [randi() % 10, randi() % 10, randi() % 10, randi() % 10,
		["AM", "PM", "??", "--"][randi() % 4]]

func _set_clock(total_minutes: int) -> void:
	clock.text = _clock_text(total_minutes)

func _clock_text(total_minutes: int) -> String:
	total_minutes = posmod(total_minutes, 24 * 60)
	@warning_ignore("integer_division")
	var h := total_minutes / 60
	var m := total_minutes % 60
	return "=== %d:%02d %s ===" % [(h + 11) % 12 + 1, m, "AM" if h < 12 else "PM"]

func finish() -> void:
	if _done or _fading:
		return
	_fading = true
	if _sequence:
		_sequence.kill()
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, FADE_OUT)
	await t.finished
	super()
