extends Control
## The main menu: each option is a face-down tarot card in a fan. Hovering turns a
## card over; clicking burns it before the option happens. The middle card is a
## random fortune, dealt fresh each visit; clicking it burns it and deals another.

const GAME_SCENE := "res://world/world.tscn"
const CARDS_SCENE := "res://menus/card_gallery.tscn"
const CARD_FOLDER := "res://cards/data"
const ROMAN := ["0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII", "XVIII", "XIX", "XX", "XXI"]

const DEAL_GAP := 0.1 # seconds between cards being dealt
const IDLE_CAPTION := "[i]Choose your fate.[/i]"

## Fan order, left to right.
const OPTIONS := [
    {"id": &"story", "title": "Story", "face": "the_fool",
        "caption": "Begin the week. Every fate you shift has a price."},
    {"id": &"endless", "title": "Endless", "face": "the_star",
        "caption": "Fate after fate, until your luck runs dry."},
    {"id": &"fortune", "title": "Fortune", "face": "", "caption": ""},
    {"id": &"cards", "title": "Cards", "face": "the_magician",
        "caption": "Study the arcana."},
    {"id": &"quit", "title": "Quit", "face": "death",
        "caption": "Leave fate to itself."},
]

@onready var hand = %Hand
@onready var caption: RichTextLabel = %Caption

var _all_cards: Array[CardData] = []
var _busy := false # true once an option is chosen

func _ready() -> void:
    _all_cards = CardBag.load_cards(CARD_FOLDER)
    caption.text = IDLE_CAPTION
    _deal()

func _deal() -> void:
    for o in OPTIONS:
        await get_tree().create_timer(DEAL_GAP).timeout
        _add(o)

func _add(o: Dictionary, index := -1) -> MenuCard:
    var face: CardData = _random_fortune() if o.id == &"fortune" else _card(o.face)
    var card: MenuCard = hand.add_card(face, index)
    card.setup_menu(o.id, o.title, "?" if o.id == &"fortune" else ROMAN[face.number])
    card.hovered.connect(_on_hovered)
    card.chosen.connect(_on_chosen)
    return card

func _card(id: String) -> CardData:
    for c in _all_cards:
        if String(c.id) == id:
            return c
    push_error("Main menu: no card with id " + id)
    return _all_cards[0]

## Any card that isn't already the face of a menu option.
func _random_fortune() -> CardData:
    var used := OPTIONS.map(func(o): return o.face)
    var pool := _all_cards.filter(func(c): return not used.has(String(c.id)))
    return pool.pick_random()

func _option(id: StringName) -> Dictionary:
    for o in OPTIONS:
        if o.id == id:
            return o
    return {}

func _on_hovered(card: MenuCard, on: bool) -> void:
    if _busy:
        return
    var o := _option(card.option)
    if not on:
        caption.text = IDLE_CAPTION
    elif card.option == &"fortune":
        caption.text = "Tonight's fortune: [color=#e6d478]%s[/color]\n[i]%s[/i]" % [
            card.data.display_name, card.data.description.strip_edges()]
    else:
        caption.text = o.caption

func _on_chosen(card: MenuCard) -> void:
    if _busy:
        return
    var o := _option(card.option)
    if card.option == &"fortune":
        _reshuffle(card, o)
        return

    _busy = true
    for c: MenuCard in hand.get_cards():
        c.lock()
        if c != card:
            create_tween().tween_property(c, "modulate:a", 0.0, 0.4)
    await card.burn()

    match card.option:
        &"story": _start(GameState.Mode.STORY)
        &"endless": _start(GameState.Mode.ENDLESS)
        &"cards": get_tree().change_scene_to_file(CARDS_SCENE)
        &"quit": get_tree().quit()

## Burns the fortune card and deals a new one into the same slot.
func _reshuffle(card: MenuCard, o: Dictionary) -> void:
    var index: int = card.get_index()
    card.lock()
    caption.text = IDLE_CAPTION
    await card.burn(0.6)
    if not _busy:
        _add(o, index)

func _start(mode: int) -> void:
    GameState.mode = mode
    get_tree().change_scene_to_file(GAME_SCENE)
