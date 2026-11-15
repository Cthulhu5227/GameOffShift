extends Node

enum Mode { STORY, ENDLESS }

## Darkness added when a cruel fate succeeds (you hurt someone on purpose).
const CRUEL_SUCCESS := 2
## Darkness added when a kind fate fails (someone got hurt on your watch).
const KIND_FAIL := 1

var mode: Mode = Mode.STORY

var story_index := 0

## How dark the player's week has become. Hidden from the player;
## StoryBranch beats use it to pick which path the story takes.
var darkness := 0

## Set per shift by the story director from ShiftData.affects_story.
var track_darkness := true

## Called by the fate popup when a fate resolves.
## Cards add their alignment (light cards are negative, dark cards positive),
## then the result adds more depending on whether the fate's goal was cruel.
func record_fate(scenario: ScenarioData, cards: Array[CardData], success: bool) -> void:
	if not track_darkness:
		return
	var change := 0
	for card in cards:
		change += card.alignment
	if scenario.cruel and success:
		change += CRUEL_SUCCESS
	elif not scenario.cruel and not success:
		change += KIND_FAIL
	darkness += change
	print("Darkness %+d -> %d" % [change, darkness])
