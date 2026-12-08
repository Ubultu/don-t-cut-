extends Node2D

func _ready() -> void:
	GameSettings.stage_changed.connect(_update_stage)
	_update_stage(GameSettings.active_stage)
	
func _update_stage (stage: String) -> void:
	$"Stage".visible = stage == "1"
	$"trees".visible = stage == "1"
	$"Stage2".visible = stage == "2"
	$"treesstage2".visible = stage == "2"
