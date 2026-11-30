class_name StoryBranch
extends Resource

## A fork in the story. Put one in a StoryData's beats list: when the story reaches it,
## it plays `dark_beats` if GameState.karma is at or below `threshold`, otherwise `light_beats`.
## The lists take the same things as the story (days, cutscenes, or more branches),
## so nest branches inside them for more than two paths, e.g. four Sunday endings.
##
## If `flag` is set, karma is ignored: it plays `light_beats` if the fate with that
## story flag succeeded, and `dark_beats` if it failed (or never happened).

## Karma (0-100, starts at 50) at or below this takes the dark path.
@export_range(0, 100) var threshold: int = 35

## Branch on a fate's result instead of karma, e.g. &"tuesday_first_date".
## Matches ScenarioData.story_flag.
@export var flag: StringName

@export var light_beats: Array[Resource] = []
@export var dark_beats: Array[Resource] = []

func is_dark() -> bool:
	if flag != &"":
		return not GameState.flag_succeeded(flag)
	return GameState.karma <= threshold

func pick() -> Array[Resource]:
	return dark_beats if is_dark() else light_beats

## For log messages, e.g. "karma 40 vs threshold 35" or "flag tuesday_first_date = true".
func describe() -> String:
	if flag != &"":
		if GameState.COMBINED_FLAGS.has(flag):
			return "flag %s = %s" % [flag, GameState.flag_succeeded(flag)]
		return "flag %s = %s" % [flag, GameState.story_flags.get(flag, "never happened")]
	return "karma %d vs threshold %d" % [GameState.karma, threshold]
