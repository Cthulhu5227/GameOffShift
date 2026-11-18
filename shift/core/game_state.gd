extends Node

enum Mode { STORY, ENDLESS }

## Karma runs from KARMA_MIN to KARMA_MAX and starts each week at KARMA_START.
const KARMA_MIN := 0
const KARMA_MAX := 100
const KARMA_START := 50
## Karma change when a cruel fate succeeds (you hurt someone on purpose).
const CRUEL_SUCCESS_KARMA := -10
## Karma change when a kind fate fails (someone got hurt on your watch).
const KIND_FAIL_KARMA := -5

var mode: Mode = Mode.STORY

var story_index := 0

signal karma_changed(value: int)

## The player's karma across the week. Higher is better: kind choices and light cards
## raise it, cruel choices and dark cards lower it. Hidden from the player;
## StoryBranch beats use it to pick which path the story takes.
var karma := KARMA_START:
	set(value):
		karma = value
		karma_changed.emit(karma)

## The ending the player last reached (e.g. &"good_ending"), or empty if none yet.
## Set by the Ending cutscene when it plays.
var last_ending: StringName = &""

## Set per shift by the story director from ShiftData.affects_story.
var track_karma := true

## Called by the fate popup when a fate resolves.
## Cards add their own karma (light cards are positive, dark cards negative),
## then the result adds more depending on whether the fate's goal was cruel.
func record_fate(scenario: ScenarioData, cards: Array[CardData], success: bool) -> void:
	if not track_karma:
		return
	var change := 0
	for card in cards:
		change += card.karma
	if scenario.cruel and success:
		change += CRUEL_SUCCESS_KARMA
	elif not scenario.cruel and not success:
		change += KIND_FAIL_KARMA
	karma = clampi(karma + change, KARMA_MIN, KARMA_MAX)
	print("Karma %+d -> %d" % [change, karma])
