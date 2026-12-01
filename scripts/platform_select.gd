extends Control

func _on_pc_button_pressed() -> void:
	GameSettings.control_node = "pc"
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
func _on_mobile_button_pressed() -> void:
	GameSettings.control_node = "mobile"
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	
	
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
