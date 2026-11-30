class_name ScenarioData
extends Resource

const MULTIPLIERS := {-2: 0.25, -1: 0.5, 0: 1.0, 1: 1.5, 2: 2.0}

enum ForcedResult { FAIR, ALWAYS_SUCCEED, ALWAYS_FAIL }

@export_group("Basic Info")
@export_file("*.png", "*.jpg") var scenario_img: String
@export_multiline var scenario_text: String
@export_range(0.0, 1.0) var base_chance: float = 0.25
## The goal is to harm someone (e.g. "Keep him in bed so everyone fails!").
## Succeeding costs karma; for kind fates, failing costs karma instead.
@export var cruel: bool = false
## Tutorial: if set, this is the only card that can be played on this fate, Spin is locked
## until it is, and the hand highlights it with a "drag it here" animation.
## Ignored if the card isn't in the player's hand.
@export var required_card: CardData
## Story: this card is put into the player's hand when the fate is opened, even if it
## wasn't picked (e.g. hand them The Devil). Pair with required_card to force it.
@export var granted_card: CardData
## Story: rig this fate so the spin always succeeds or always fails, whatever cards
## are played. (To rig only one card on a fate, use a ForceResultEffect in card_outcomes.)
@export var forced_result: ForcedResult = ForcedResult.FAIR
## Story: if set, whether this fate succeeded is remembered for the rest of the week
## under this name (GameState.story_flags), so a later StoryBranch can check it.
## e.g. &"tuesday_first_date"
@export var story_flag: StringName
## Story: this fate only shows up if every flag listed here went the way given
## (true = that fate succeeded, false = it failed or never happened).
## Leave empty for a fate that always shows up. Checked when the day starts.
## e.g. {&"tuesday_first_date": true, &"tuesday_best_friend": false}
@export var required_flags: Dictionary[StringName, bool] = {}

@export_group("Trait Weights")
@export_range(-2, 2) var physical: int = 0
@export_range(-2, 2) var insight: int = 0
@export_range(-2, 2) var charisma: int = 0
@export_range(-2, 2) var order: int = 0
@export_range(-2, 2) var chaos: int = 0

@export_group("Outcomes")
@export_multiline var default_success: String
@export_multiline var default_fail: String
@export var card_outcomes: Array[CardOutcome] = []

@export_group("Trait Outcomes")
@export_multiline var physical_success: String
@export_multiline var physical_fail: String
@export_multiline var insight_success: String
@export_multiline var insight_fail: String
@export_multiline var charisma_success: String
@export_multiline var charisma_fail: String
@export_multiline var order_success: String
@export_multiline var order_fail: String
@export_multiline var chaos_success: String
@export_multiline var chaos_fail: String

## Whether this fate's required_flags all match what happened earlier this week.
func is_available() -> bool:
	for flag in required_flags:
		if GameState.flag_succeeded(flag) != required_flags[flag]:
			return false
	return true

func get_multiplier(t: StringName) -> float:
	return MULTIPLIERS[get(t)]

func get_weights() -> PackedFloat32Array:
	var w := PackedFloat32Array()
	for t in CardData.TRAITS:
		w.append(get_multiplier(t))
	return w

func get_outcome_text(t: StringName, card: CardData, success: bool) -> String:
	var wedge_text: String = get(String(t) + ("_success" if success else "_fail"))
	if wedge_text != "":
		return wedge_text
	if card:
		for o in card_outcomes:
			if o.card and o.card.id == card.id:
				var ct := o.success_text if success else o.fail_text
				if ct != "":
					return ct
	return default_success if success else default_fail

func get_card_effects(card: CardData) -> Array[CardEffect]:
	for o in card_outcomes:
		if o.card and o.card.id == card.id:
			return o.effects
			
	return []
