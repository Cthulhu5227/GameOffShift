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

## Beats a StoryDetourEffect wants to play next. When set, the current day ends after
## its fate closes and the story director plays these instead.
var story_detour: Array[Resource] = []

## Results of fates that have a ScenarioData.story_flag: flag name -> true (succeeded)
## or false (failed). A flag that's missing means that fate never happened this week.
## Cleared at the start of each week.
var story_flags: Dictionary[StringName, bool] = {}

## Flags that sum up several fates: true if ANY of the listed fates succeeded.
## Use them anywhere a flag goes (StoryBranch.flag, ScenarioData.required_flags).
const COMBINED_FLAGS := {
	&"has_wife": [&"wednesday_married", &"thursday_married"],
	&"has_friend": [&"tuesday_best_friend", &"wednesday_meet_friend", &"wednesday_new_friend",
			&"thursday_meet_friend", &"thursday_new_friend"],
	&"has_kids": [&"thursday_children"],
}

## Whether the fate with this story flag succeeded this week (false if it failed or never happened).
func flag_succeeded(flag: StringName) -> bool:
	if COMBINED_FLAGS.has(flag):
		return COMBINED_FLAGS[flag].any(func(f): return story_flags.get(f, false))
	return story_flags.get(flag, false)

## Set per shift by the story director from ShiftData.affects_story.
var track_karma := true

## Called by the fate popup when a fate resolves.
## Cards add their own karma (light cards are positive, dark cards negative),
## then the result adds more depending on whether the fate's goal was cruel.
func record_fate(scenario: ScenarioData, cards: Array[CardData], success: bool) -> void:
	if scenario.story_flag != &"":
		story_flags[scenario.story_flag] = success
		print("Story flag %s = %s" % [scenario.story_flag, success])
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
