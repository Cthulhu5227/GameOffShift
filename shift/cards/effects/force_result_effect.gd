class_name ForceResultEffect
extends CardEffect

## Rigs the fate: the spin always lands on a success (or always on a fail),
## whatever the web looks like. Put it in a scenario's CardOutcome to rig only that combo,
## e.g. The Fool on Mountain Biking always fails.

@export var success := false

func on_played(popup: Node, _card: CardData) -> void:
	popup.forced_success = success
