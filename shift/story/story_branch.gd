class_name StoryBranch
extends Resource

## A fork in the story. Put one in a StoryData's beats list: when the story reaches it,
## it plays `dark_beats` if GameState.darkness is at or above `threshold`, otherwise `light_beats`.
## The lists take the same things as the story (days, cutscenes, or more branches),
## so nest branches inside them for more than two paths, e.g. four Friday endings.

## Darkness at or above this takes the dark path.
@export var threshold: int = 3

@export var light_beats: Array[Resource] = []
@export var dark_beats: Array[Resource] = []

func pick() -> Array[Resource]:
	return dark_beats if GameState.darkness >= threshold else light_beats
