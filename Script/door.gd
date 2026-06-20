extends Area2D

@export var keypad_ui: Control
@onready var  animation_player = $AnimationPlayer


func _ready():
	# تأخير بسيط للتأكد من أن لوحة المفاتيح جاهزة
	await get_tree().process_frame

	if keypad_ui:
		keypad_ui.hide()
		if not keypad_ui.keypad_result.is_connected(_on_keypad_result):
			keypad_ui.keypad_result.connect(_on_keypad_result)



func _on_body_entered(body):
	
	if body.is_in_group("players"):
		print("اللاعب وصل الباب. إظهار الكيباد.")
		if keypad_ui:
			keypad_ui.show()

func _on_body_exited(body):
	if body.is_in_group("players"):
		var players_inside = get_overlapping_bodies().filter(func(b): return b.is_in_group("players"))
		if players_inside.size() == 0 and keypad_ui:
			print("اللاعب غادر. إخفاء الكيباد.")
			keypad_ui.hide()

func _on_keypad_result(success: bool):
	if keypad_ui:
		keypad_ui.hide()
	if success:
		print("✅ الرمز صحيح — الباب يفتح")
			
		# تشغيل صوت فتح الباب
		var sound = $door_sound
		if sound:
			sound.play()
		
		# تأخير بسيط قبل إزالة الباب (حتى يشتغل الصوت)
		await get_tree().create_timer(0.8).timeout
		animation_player.play("DoorSound")
	else:
		print("❌ الرمز خطأ — الباب يبقى مغلق")
		
		
		
