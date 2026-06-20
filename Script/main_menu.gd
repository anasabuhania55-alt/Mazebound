extends Control

func _on_start_button_pressed() -> void:
	$ButtonSound.play()
	await $ButtonSound.finished
	get_tree().change_scene_to_file("res://Scenes/game.tscn")
	


func _on_options_button_pressed() -> void:
	$ButtonSound.play()
	await $ButtonSound.finished
	get_tree().change_scene_to_file("res://Scenes/player_controls.tscn")
	



func _on_exit_button_pressed() -> void:
	$ButtonSound.play()
	await $ButtonSound.finished
	get_tree().quit()
	
