extends ColorRect

signal started_revealing_text
signal finished_revealing_text
signal _next

@export var reveal_interval: float = 0.01
@export var texts: Array[String]
@export_file var next: String

var index: int = 0
var skip: bool = false

@onready var label := %Label as Label
@onready var arrow := %Arrow as Arrow
@onready var trans := %AnimationPlayer as AnimationPlayer

func _ready() -> void:
	Data.elapsing = false
	arrow.hide()


func _input(event: InputEvent) -> void:
	if (
			(event is InputEventKey or event is InputEventJoypadButton)
			and (event.is_action_pressed("ui_accept")
			or event.is_action_pressed("ui_cancel"))
	):
		if arrow.visible:
			label.text = ""
			_next.emit()
		else:
			skip = true


func _on_started_revealing_text() -> void:
	arrow.hide()


func _on_finished_revealing_text() -> void:
	arrow.show()


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_in":
		process()
	elif anim_name == "fade_out":
		get_tree().change_scene_to_file(next)


func process() -> void:
	for text in texts:
		await write(text.format({
			"elapsed": Time.get_time_string_from_unix_time(
					Data.elapsed as int).substr(3)
		}))
	trans.play("fade_out")


func write(text: String) -> void:
	label.text = ""
	show()
	started_revealing_text.emit()

	for i in text.length():
		if skip:
			label.text = text
			skip = false
			break
		label.text += text[i]
		await get_tree().create_timer(reveal_interval).timeout

	finished_revealing_text.emit()
	await _next
