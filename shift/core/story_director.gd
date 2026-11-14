class_name StoryDirector
extends Node

const STORY := preload("res://story/data/the_week.tres")
const ENDLESS_SHIFT := preload("res://story/data/baseline.tres")
const DAY_INTRO := preload("res://story/cutscenes/day_intro.tscn")
const MAIN_MENU := "res://menus/main_menu.tscn"

@onready var shift_manager: ShiftManager = $"../ShiftManager"
@onready var ui = $"../UI"

func _ready() -> void:
    if GameState.mode == GameState.Mode.STORY:
        run_story(STORY)
    else:
        run_endless()

func run_story(story: StoryData) -> void:
    for i in range(GameState.story_index, story.beats.size()):
        GameState.story_index = i
        var beat := story.beats[i]
        if beat is ShiftData:
            await play_day_intro(beat)
            var result: Dictionary = await shift_manager.run_shift(beat)
            print("%s over: %d successes, quota met: %s" % [beat.display_name, result.successes, result.quota_met])
        elif beat is PackedScene:
            await play_cutscene(beat)
        else:
            push_warning("Story beat %d is neither a ShiftData nor a cutscene scene: %s" % [i, beat])

    GameState.story_index = 0
    get_tree().change_scene_to_file(MAIN_MENU)

func run_endless() -> void:
    while true:
        await shift_manager.run_shift(ENDLESS_SHIFT)

func play_day_intro(shift: ShiftData) -> void:
    var intro: DayIntro = DAY_INTRO.instantiate()
    intro.setup(shift)
    ui.cutscene_layer.add_child(intro)
    await intro.finished
    intro.queue_free()

func play_cutscene(scene: PackedScene) -> void:
    if scene == null:
        return

    var cutscene: Cutscene = scene.instantiate()
    ui.cutscene_layer.add_child(cutscene)
    await cutscene.finished
    cutscene.queue_free()
