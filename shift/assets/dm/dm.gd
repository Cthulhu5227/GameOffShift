extends Node3D

func _ready() -> void:
	var anim := find_child("AnimationPlayer") as AnimationPlayer
	if anim:
		anim.play("Idle")
	else:
		push_error("No AnimationPlayer found under " + name)
