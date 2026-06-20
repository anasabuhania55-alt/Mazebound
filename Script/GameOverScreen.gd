extends VBoxContainer # أو الجذر تبع واجهتك

func _on_restart_button_pressed() -> void:
	var sound = get_node_or_null("ButtonSound")
	if sound:
		sound.play()
		await sound.finished

	# استدعاء إعادة التشغيل من الـGameManager
	var gm = get_node_or_null("/root/GameManager")
	if gm:
		gm.reset()  # ← هنا رح يعيد القلوب + المفاتيح + العملات
	else:
		print("⚠️ لم يتم العثور على GameManager")

	# رجوع إلى مشهد اللعبة الرئيسي
	get_tree().change_scene_to_file("res://Scenes/game.tscn")


func _on_quit_button_pressed() -> void:
	var sound = get_node_or_null("ButtonSound")
	if sound:
		sound.play()
		await sound.finished

	get_tree().quit()
