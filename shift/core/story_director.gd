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
    GameState.story_detour = []
    if GameState.story_index == 0:
        GameState.karma = GameState.KARMA_START # fresh week
        GameState.story_flags.clear()

    for i in range(GameState.story_index, story.beats.size()):
        GameState.story_index = i
        if await play_beat(story.beats[i], "beat %d" % i):
            print("Story ended at beat %d: %s" % [i, GameState.last_ending])
            break

    GameState.story_index = 0
    get_tree().change_scene_to_file(MAIN_MENU)

## Plays one beat: a day, a cutscene, or a branch (which plays its chosen beats in turn).
## `where` is only for log messages, e.g. "beat 3 > 1".
## Returns true if an Ending was played, meaning the story is over.
func play_beat(beat: Resource, where: String) -> bool:
    if beat is ShiftData:
        await play_day_intro(beat)
        var chosen: Array[CardData] = []
        if beat.let_player_choose:
            chosen = await choose_cards(beat)
        GameState.track_karma = beat.affects_story
        var result: Dictionary = await shift_manager.run_shift(beat, chosen)
        print("%s over: %d successes, quota met: %s, karma: %d" % [beat.display_name, result.successes, result.quota_met, GameState.karma])
        if not GameState.story_detour.is_empty():
            # A card effect (StoryDetourEffect) cut the day short and picked what comes next.
            var detour: Array[Resource] = GameState.story_detour
            GameState.story_detour = []
            print("Detour after %s: %d beats" % [beat.display_name, detour.size()])
            for j in detour.size():
                if await play_beat(detour[j], "%s > detour %d" % [where, j]):
                    return true
    elif beat is PackedScene:
        return await play_cutscene(beat)
    elif beat is StoryBranch:
        print("Branch at %s: %s -> %s path" % [where, beat.describe(), "dark" if beat.is_dark() else "light"])
        var path: Array[Resource] = beat.pick()
        for j in path.size():
            if await play_beat(path[j], "%s > %d" % [where, j]):
                return true
    else:
        push_warning("Story %s is not a ShiftData, cutscene scene or StoryBranch: %s" % [where, beat])
    return false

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

## Returns true if the cutscene was an Ending (the story is over).
func play_cutscene(scene: PackedScene) -> bool:
    if scene == null:
        return false

    var cutscene: Cutscene = scene.instantiate()
    var is_ending := cutscene is Ending
    ui.cutscene_layer.add_child(cutscene)
    await cutscene.finished
    cutscene.queue_free()
    return is_ending
