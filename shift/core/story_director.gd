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
    if GameState.story_index == 0:
        GameState.darkness = 0 # fresh week

    for i in range(GameState.story_index, story.beats.size()):
        GameState.story_index = i
        await play_beat(story.beats[i], "beat %d" % i)

    GameState.story_index = 0
    get_tree().change_scene_to_file(MAIN_MENU)

## Plays one beat: a day, a cutscene, or a branch (which plays its chosen beats in turn).
## `where` is only for log messages, e.g. "beat 3 > 1".
func play_beat(beat: Resource, where: String) -> void:
    if beat is ShiftData:
        await play_day_intro(beat)
        var chosen: Array[CardData] = []
        if beat.let_player_choose:
            chosen = await choose_cards(beat)
        GameState.track_darkness = beat.affects_story
        var result: Dictionary = await shift_manager.run_shift(beat, chosen)
        print("%s over: %d successes, quota met: %s, darkness: %d" % [beat.display_name, result.successes, result.quota_met, GameState.darkness])
    elif beat is PackedScene:
        await play_cutscene(beat)
    elif beat is StoryBranch:
        var dark: bool = GameState.darkness >= beat.threshold
        print("Branch at %s: darkness %d vs threshold %d -> %s path" % [where, GameState.darkness, beat.threshold, "dark" if dark else "light"])
        var path: Array[Resource] = beat.pick()
        for j in path.size():
            await play_beat(path[j], "%s > %d" % [where, j])
    else:
        push_warning("Story %s is not a ShiftData, cutscene scene or StoryBranch: %s" % [where, beat])

func run_endless() -> void:
    while true:
        await shift_manager.run_shift(ENDLESS_SHIFT)

## Shows the card picker: the player chooses hand_size cards from the day's pool
## (or every card if the pool is empty). Special cards are never offered.
## Returns an empty array if there's nothing to choose, so the hand is dealt as normal.
func choose_cards(shift: ShiftData) -> Array[CardData]:
    var source: Array[CardData] = shift.cards if not shift.cards.is_empty() else shift_manager.card_bag.all_cards()
    var options: Array[CardData] = []
    for card in source:
        if not card.special:
            options.append(card)
    for card in shift.required_picks: # always offer required cards, even special ones
        if card not in options:
            options.append(card)
    if options.size() <= shift.hand_size and shift.required_picks.is_empty():
        return [] # no real choice to make
    options.sort_custom(func(a: CardData, b: CardData): return a.number < b.number)

    var picker := CardPicker.new().setup(options, shift.hand_size, shift.required_picks, shift.picker_hint)
    ui.cutscene_layer.add_child(picker)
    var picked: Array = await picker.chosen
    picker.queue_free()
    var result: Array[CardData] = []
    result.assign(picked)
    return result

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
