class_name Arrow
extends Control

var tween: Tween

@onready var texture := %TextureRect as TextureRect


func _on_visibility_changed() -> void:
	if visible:
		start.call_deferred()
	else:
		stop.call_deferred()


func start() -> void:
	tween = create_tween()
	tween.set_loops()
	tween.tween_property(texture, "position", Vector2(0, 2), 0.25)
	tween.tween_property(texture, "position", Vector2(0, 0), 0.25)


func stop() -> void:
	if tween:
		tween.kill()
