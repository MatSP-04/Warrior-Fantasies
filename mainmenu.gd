extends Control

func _on_playbutton_pressed() -> void:
	print("Play pressed!")  # test line
	get_tree().change_scene_to_file("res://node_2d.tscn")

func _on_optionsbutton_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/OptionsMenu.tscn")

func _on_quitbutton_pressed() -> void:
	get_tree().quit()
