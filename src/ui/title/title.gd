extends TextureRect

var disabled: bool = true


func _ready() -> void:
	Music.play_file(Music.MUS_TITLE)


func _input(event: InputEvent) -> void:
	if not disabled:
		if (
				(event is InputEventKey or event is InputEventJoypadButton)
				and event.is_action_pressed("ui_accept")
		):
			get_tree().change_scene_to_file("res://data/dialogue/opening.tscn")


func _on_animation_finished(anim_name: StringName) -> void:
	disabled = false
