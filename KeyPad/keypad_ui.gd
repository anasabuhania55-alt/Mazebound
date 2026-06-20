extends Control

signal keypad_result(success: bool)

@export var correct_code: String = "1984"
var current_input: String = ""

@onready var display_label: Label = $Background/DisplayLabel

func _ready():
	# ربط جميع الأزرار الرقمية
	for i in range(10):
		var btn = get_node("Background/Button" + str(i))
		if not btn.pressed.is_connected(func(): _add_digit(str(i))):
			btn.pressed.connect(func(): _add_digit(str(i)))

	# ربط زر التأكيد
	if not $Background/ButtonConfirm.pressed.is_connected(_on_button_confirm_pressed):
		$Background/ButtonConfirm.pressed.connect(_on_button_confirm_pressed)

	# ربط زر المسح
	if not $Background/ButtonClear.pressed.is_connected(_on_button_clear_pressed):
		$Background/ButtonClear.pressed.connect(_on_button_clear_pressed)

	# إخفاء اللوحة بالبداية
	hide()

func _add_digit(digit: String):
	current_input += digit
	update_display()

func update_display():
	display_label.text = current_input

func _on_button_confirm_pressed():
	if current_input == correct_code:
		keypad_result.emit(true)
	else:
		keypad_result.emit(false)
	_on_button_clear_pressed()

func _on_button_clear_pressed():
	current_input = ""
	update_display()
