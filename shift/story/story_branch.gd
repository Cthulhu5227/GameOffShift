class_name StoryBranch
extends Resource

## A fork in the story. Put one in a StoryData's beats list: when the story reaches it,
## it plays `dark_beats` if GameState.karma is at or below `threshold`, otherwise `light_beats`.
## The lists take the same things as the story (days, cutscenes, or more branches),
## so nest branches inside them for more than two paths, e.g. four Sunday endings.

## Karma (0-100, starts at 50) at or below this takes the dark path.
@export_range(0, 100) var threshold: int = 35

@export var light_beats: Array[Resource] = []
@export var dark_beats: Array[Resource] = []

func is_dark() -> bool:
	return GameState.karma <= threshold

func pick() -> Array[Resource]:
	return dark_beats if is_dark() else light_beats
