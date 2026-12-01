extends Control

var backround_tween: Tween

func _on_pc_button_pressed() -> void:
	GameSettings.control_node = "pc"
	get_tree().change_scene_to_file("res://scenes/main.tscn")
func _on_mobile_button_pressed() -> void:
	GameSettings.control_node = "mobile"
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_pc_button_mouse_entered() -> void:
	var tween = create_tween()
	tween.tween_property($PCButton, "scale", Vector2(1.1, 1.1), 0.2)
	tween.parallel().tween_property($PCButton, "rotation_degrees", 5.0, 0.2)
func _on_pc_button_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property($PCButton, "scale", Vector2(1.0, 1.0), 0.2)
	tween.parallel().tween_property($PCButton, "rotation_degrees", 0.0, 0.2)


func _on_mobile_button_mouse_entered() -> void:
	var tween = create_tween()
	tween.tween_property($MobileButton, "scale", Vector2(1.1, 1.1), 0.2)
	tween.parallel().tween_property($MobileButton, "rotation_degrees", 5.0, 0.2)
func _on_mobile_button_mouse_exited() -> void:
	var tween = create_tween()
	tween.tween_property($MobileButton, "scale", Vector2(1.0, 1.0), 0.2)
	tween.parallel().tween_property($MobileButton, "rotation_degrees", 0.0, 0.2)

func animate_backround():
	backround_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	backround_tween.tween_property($TiledBackround, "position", Vector2(604, 319), 8.0).set_trans(Tween.TRANS_LINEAR)
	backround_tween.tween_property($TiledBackround, "position", Vector2(596, 319), 5.0).set_trans(Tween.TRANS_LINEAR)

#func _ready() -> void:
	#animate_backround()
