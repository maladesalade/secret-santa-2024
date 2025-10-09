class_name Player
extends Sprite2D

enum Direction { LEFT, RIGHT, UP, DOWN }

@export var movement_duration := 0.25

var moving: bool = false

func set_direction(direction: Direction) -> void:
	match direction:
		Direction.LEFT:
			frame_coords = Vector2i(1, 1)
		Direction.RIGHT:
			frame_coords = Vector2i(1, 0)
		Direction.UP:
			frame_coords = Vector2i(0, 1)
		Direction.DOWN:
			frame_coords = Vector2i(0, 0)


func move(direction: Direction) -> void:
	moving = true
	var tween = create_tween()
	match direction:
		Direction.LEFT:
			tween.tween_property(self, "position", Vector2(-16, 0), 
					movement_duration).as_relative()
		Direction.RIGHT:
			tween.tween_property(self, "position", Vector2(16, 0), 
					movement_duration).as_relative()
		Direction.UP:
			tween.tween_property(self, "position", Vector2(0, -16), 
					movement_duration).as_relative()
		Direction.DOWN:
			tween.tween_property(self, "position", Vector2(0, 16), 
					movement_duration).as_relative()
	await tween.finished
	moving = false
