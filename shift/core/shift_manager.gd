class_name ShiftManager
extends Node

signal shift_started(shift: ShiftData)
signal fate_resolved(success: bool)
signal shift_ended(result: Dictionary)

@onready var ui = $"../UI"
@onready var card_bag: CardBag = $"../CardBag"
@onready var scenario_bag: ScenarioBag = $"../ScenarioBag"

var _shift: ShiftData
var _queue: Array[ScenarioData] = []
var _on_map := 0
var _resolved := 0
var _successes := 0
var _fate_count := 0

func _ready() -> void:
    ui.fate_finished.connect(_on_fate_finished)

## `chosen`: cards the player picked for this shift. If empty, the hand is dealt at random.
func run_shift(shift: ShiftData, chosen: Array[CardData] = []) -> Dictionary:
    _shift = shift
    _on_map = 0
    _resolved = 0
    _successes = 0
    _queue = _pick_scenarios(shift)
    # Counted once at the start: a fate finishing today can't add or remove today's other fates.
    _fate_count = _queue.size()
    card_bag.set_pool(shift.cards)
    if chosen.is_empty():
        for i in shift.hand_size:
            _deal_card()
    else:
        for card in chosen:
            card_bag.hold(card)
            ui.hand.add_card(card)

    shift_started.emit(shift)
    _fill_map()
    if _fate_count == 0: # every fate was filtered out by required_flags: nothing to do today
        push_warning("%s has no fates whose required_flags match; ending it straight away." % shift.display_name)
        _end_shift.call_deferred() # deferred so the await below is already listening
    return await shift_ended

func _pick_scenarios(shift: ShiftData) -> Array[ScenarioData]:
    if not shift.scenarios.is_empty():
        return shift.get_available_scenarios()
    
    var picked: Array[ScenarioData] = []
    for i in shift.fate_count:
        picked.append(scenario_bag.draw())
    return picked

func _fill_map() -> void:
    while _on_map < _shift.max_fates_on_map and not _queue.is_empty():
        _on_map += 1
        ui.spawn_fate(_queue.pop_front(), _shift.chance_modifier)

func _on_fate_finished(success: bool) -> void:
    _on_map -= 1
    _resolved += 1
    if success:
        _successes += 1
    
    fate_resolved.emit(success)
    for i in _shift.draw_per_fate:
        _deal_card()
    
    if not GameState.story_detour.is_empty():
        ui.clear_fates() # the story is going elsewhere: skip the rest of today
        _end_shift()
    elif _resolved >= _fate_count:
        _end_shift()
    else:
        _fill_map()

func _end_shift() -> void:
    if not _shift.keep_leftover_cards:
        ui.discard_hand()
    shift_ended.emit({
        "shift": _shift,
        "successes": _successes,
        "failures": _resolved - _successes,
        "quota_met": _successes >= _shift.quota,
    })

func _deal_card() -> void:
    var card := card_bag.draw()
    if card:
        ui.hand.add_card(card)