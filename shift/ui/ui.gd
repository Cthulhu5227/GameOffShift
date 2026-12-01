extends Control

signal fate_finished(success: bool)

const ScenarioMarker = preload("res://scenarios/scenario_marker.tscn")
const ScenarioUI = preload("res://scenarios/scenario.tscn")

@onready var scenario_layer: Control = $ScenarioLayer
@onready var hand = $Hand
@onready var menu_button: Button = %MenuButton
@onready var pause_menu = %PauseMenu
@onready var card_bag: CardBag = $"../CardBag"
@onready var cutscene_layer: Control = $CutsceneLayer
@onready var markers: Node3D = $"../Markers"
@onready var karma_label: Label = %KarmaLabel

func _ready() -> void:
	menu_button.pressed.connect(pause_menu.open)
	hand.card_played.connect(_on_card_played)
	GameState.karma_changed.connect(_update_karma)
	_update_karma(GameState.karma) # show the starting value right away

func _update_karma(value: int) -> void:
	karma_label.text = "Karma: %d" % value

func spawn_fate(scenario: ScenarioData, chance_bonus := 0.0) -> void:
	var marker = ScenarioMarker.instantiate()
	marker.clicked.connect(_open_scenario.bind(marker, scenario, chance_bonus))
	markers.add_child(marker)
	if markers.has_method("place"):
		# City scenes: the Markers node (CityMarkers) puts it above a building.
		markers.place(marker)
	else:
		# Random spot on the ground (X/Z; Y is up). Set after add_child so global_position works.
		marker.global_position = Vector3(randf_range(-1.5, 1.5), 0.0, randf_range(-1.5, 1.5))

func _open_scenario(marker: Area3D, scenario: ScenarioData, chance_bonus: float) -> void:
	marker.queue_free()
	if scenario.granted_card and not _hand_has(scenario.granted_card):
		card_bag.hold(scenario.granted_card)
		hand.add_card(scenario.granted_card)
	var popup = ScenarioUI.instantiate()
	popup.chance_bonus = chance_bonus
	popup.guide_hand = hand # for tutorial drag hints
	popup.setup(scenario)
	var outcome := {"success": false}
	popup.rolled.connect(func(s): outcome.success = s)
	popup.closed.connect(func(): fate_finished.emit(outcome.success))
	scenario_layer.add_child(popup)

## True if that card is already in the hand (e.g. picked in the final card picker).
func _hand_has(card: CardData) -> bool:
	return hand.get_cards().any(func(view): return view.data.id == card.id)

## Removes every fate marker still waiting on the map.
func clear_fates() -> void:
	for marker in markers.get_children():
		marker.queue_free()

func discard_hand() -> void:
	for view in hand.get_cards():
		card_bag.return_card(view.data)
		view.queue_free()

func _on_card_played(card: CardData) -> void:
	card_bag.return_card(card)
