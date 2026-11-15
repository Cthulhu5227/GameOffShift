class_name Sfx
extends RefCounted

## One-shot sound effects. Sfx.play(self, Sfx.CARD_BURN) plays a sound attached to a node;
## it stops if that node is freed, and cleans itself up when done.
## The WAVs in assets/audio/sfx are synthesized placeholders: replace the files to change the sounds.

const FATE_SPIN := preload("res://assets/audio/sfx/fate_spin.wav")
const ROULETTE_SPIN := preload("res://assets/audio/sfx/roulette_spin.wav")
const FATE_LAND := preload("res://assets/audio/sfx/fate_land.wav")
const CARD_BURN := preload("res://assets/audio/sfx/card_burn.wav")

## `pitch_jitter` randomly shifts the pitch by up to that much (0.1 = ±10%) so repeats sound less samey.
static func play(parent: Node, stream: AudioStream, volume_db := 0.0, pitch_jitter := 0.0) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = volume_db
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.finished.connect(p.queue_free)
	parent.add_child(p)
	p.play()
	return p
