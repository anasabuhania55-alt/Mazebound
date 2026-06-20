extends Area2D

@onready var timer: Timer = $Timer

func _on_body_entered(body: Node2D) -> void:
	if body.has_node("AnimatedSprite2D") and body.has_method("get_last_direction"):
		var sprite = body.get_node("AnimatedSprite2D")
		var direction = body.get_last_direction()  # Make sure your player has this method or variable
		sprite.play("Death " + direction)  # e.g., death_U, death_D, death_L, death_R
	Engine.time_scale = 0.5
	if body.has_node("CollisionShape2D"):
		body.get_node("CollisionShape2D").disabled = true
	timer.start()

func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()
