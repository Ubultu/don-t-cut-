extends Node

signal stage_changed(stage: String)

var control_mode = "pc"
var active_stage = "1"

func set_stage(stage: String) -> void:
	if active_stage == stage:
		return
	active_stage = stage
	stage_changed.emit(stage)
