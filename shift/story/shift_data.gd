class_name ShiftData
extends Resource

## One work shift: which fates come up, what cards you get, and what
## counts as a good shift. Story mode uses a list of these (Monday..Friday);
## Endless can start from the baseline and make it harder each shift.

@export_group("Info")
@export var display_name: String = "Shift"

## Clock time this shift starts (24-hour), shown on the day's title card.
@export_range(0, 23) var start_hour: int = 9
@export_range(0, 59) var start_minute: int = 0

## Scrambles the day's title card: the name and clock keep flickering through
## garbled characters (e.g. the Ending Day after a death).
@export var glitched_intro: bool = false

## Shown when the shift starts, e.g. a memo from Jett.
@export_multiline var intro_text: String = ""

## Whether this day's results change karma. Turn off for tutorial days
## so a rough first try doesn't change which path the story takes.
@export var affects_story: bool = true

@export_group("Fates")

## How many fates happen this shift. Ignored if `scenarios` is filled in.
@export_range(1, 20) var fate_count: int = 5

## Fixed fates, in order (for Story). Leave empty to pick at random.
## Fates whose required_flags don't match this week's results are skipped.
@export var scenarios: Array[ScenarioData] = []

## How many fate markers can be on the map at the same time.
## 1 = one at a time (like now); higher = choose which to tackle first.
@export_range(1, 10) var max_fates_on_map: int = 3

## Added to every fate's base chance this shift. Negative = harder.
@export_range(-0.5, 0.5, 0.05) var chance_modifier: float = 0.0

@export_group("Cards")

## Cards dealt at the start of the shift (or picked, if the player chooses).
@export_range(1, 15) var hand_size: int = 6

## Story mode: the player chooses `hand_size` cards from `cards` (or every card if
## that's empty) before the shift starts. Special cards are never offered.
## Turn off for a fixed or random hand, e.g. the tutorial.
@export var let_player_choose: bool = true

## Tutorial: cards the player must pick in the card picker. They pulse until taken;
## other cards can only fill whatever slots are left (none, if this fills the hand).
@export var required_picks: Array[CardData] = []

## Note shown on the card picker, e.g. Jett explaining the choice. BBCode allowed.
@export_multiline var picker_hint: String = ""

## Story finale: the last fate is held back. Once the others are done, the card picker
## opens again offering only that fate's Granted Card (or Required Card), then the
## last fate appears on the map.
@export var final_card_pick: bool = false

## Note shown on that final card picker. BBCode allowed.
@export_multiline var final_pick_hint: String = ""

## Extra cards drawn each time a fate is resolved (0 = no refills).
@export_range(0, 5) var draw_per_fate: int = 0

## Keep unplayed cards for the next shift, or discard them.
@export var keep_leftover_cards: bool = false

## Cards that can be drawn this shift. Leave empty to draw from every card.
@export var cards: Array[CardData] = []

@export_group("Quota")

## Successes needed to keep Jett happy. 0 = no quota.
@export_range(0, 20) var quota: int = 3


## The fixed fates that apply this week (see ScenarioData.required_flags).
func get_available_scenarios() -> Array[ScenarioData]:
	var available: Array[ScenarioData] = []
	available.assign(scenarios.filter(func(s: ScenarioData): return s.is_available()))
	return available

## The number of fates this shift will actually have.
func get_fate_count() -> int:
	return get_available_scenarios().size() if not scenarios.is_empty() else fate_count
