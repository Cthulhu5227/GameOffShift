class_name StoryDetourEffect
extends CardEffect

## Sends the story down a different path. When the fate's result matches `trigger`,
## the current day ends as soon as the result closes (any fates left are skipped),
## then `beats` play instead of the rest of the day. Put an Ending last in `beats`
## to finish the story there, e.g. Ending Day then the bad ending.

enum Trigger { ALWAYS, ON_SUCCESS, ON_FAIL }

@export var trigger: Trigger = Trigger.ON_FAIL
## Same kinds of beats as a story: days, cutscene scenes, branches or endings.
@export var beats: Array[Resource] = []

func on_rolled(_popup: Node, success: bool) -> void:
	if GameState.mode != GameState.Mode.STORY:
		return
	var hit := trigger == Trigger.ALWAYS \
		or (trigger == Trigger.ON_SUCCESS and success) \
		or (trigger == Trigger.ON_FAIL and not success)
	if hit:
		GameState.story_detour = beats
