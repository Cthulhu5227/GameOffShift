class_name StoryData
extends Resource

## The story, played in order. Each beat is either a ShiftData (a work day)
## or a cutscene scene (.tscn whose root extends Cutscene).
@export var beats: Array[Resource] = []
