extends Control

var backround_tween: Tween

func _on_platform_select_button_pressed() -> void:
	GameSettings.control_mode = "platformselect"
	get_tree().change_scene_to_file("res://scenes/platform_select.tscn")

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func animate_backround():
	backround_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	backround_tween.tween_property($TiledBackround, "position", Vector2(604, 319), 8.0).set_trans(Tween.TRANS_LINEAR)
	backround_tween.tween_property($TiledBackround, "position", Vector2(596, 319), 5.0).set_trans(Tween.TRANS_LINEAR)

#func _ready() -> void:
	#animate_backround()
