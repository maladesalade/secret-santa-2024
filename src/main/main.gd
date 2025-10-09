extends Node2D

const BLUE_FG_COLOR = Color("#444454")
const YELLOW_FG_COLOR = Color("#5f4646")
const GREEN_FG_COLOR = Color("#445444")
const RED_FG_COLOR = Color("#5f4646")

var disabled: bool = true
var steps: int:
	set(new):
		steps = new
		steps_label.text = str(new)
var elapsed: float = 0

@onready var map: Map
@onready var player := %Player as Player
@onready var frame := %Frame as TextureRect
@onready var steps_icon := %StepsIcon as TextureRect
@onready var level_icon := %LevelIcon as TextureRect
@onready var steps_label := %StepsLabel as Label
@onready var level_label := %LevelLabel as Label
@onready var timer_label := %TimerLabel as Label
@onready var trans := %AnimationPlayer as AnimationPlayer
@onready var sfx := %AudioStreamPlayer as AudioStreamPlayer

func _ready() -> void:
	Data.elapsing = true
	load_map(0)
	trans.play("fade_in")
	await trans.animation_finished
	disabled = false


func _process(delta: float) -> void:
	timer_label.text = Time.get_time_string_from_unix_time(
			Data.elapsed as int).substr(3)


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton:
		if not player.moving and not disabled:
			if event.is_action_pressed("ui_cancel"):
				switch_map()
			var direction: Player.Direction
			if event.is_action_pressed("ui_left", true):
				direction = Player.Direction.LEFT
			elif event.is_action_pressed("ui_right", true):
				direction = Player.Direction.RIGHT
			elif event.is_action_pressed("ui_up", true):
				direction = Player.Direction.UP
			elif event.is_action_pressed("ui_down", true):
				direction = Player.Direction.DOWN
			else:
				return
				
			player.set_direction(direction)
			var new_pos := check_direction(direction)
			if new_pos != Vector2i(-1, -1):
				map.update(new_pos)
				player.move(direction)
				
				var atlas_coords := map.get_cell_atlas_coords(new_pos)
				if atlas_coords == Vector2i(3, 0):
					Data.level += 1
					switch_map()
				else:
					steps -= 1
					if steps == 0:
						switch_map()


func _on_map_changed():
	sfx.play()


func switch_map() -> void:
	disabled = true
	trans.play("fade_out")
	await trans.animation_finished
	load_map(Data.level)
	player.frame_coords = Vector2i(0, 0)
	trans.play("fade_in")
	await trans.animation_finished
	disabled = false


func load_map(index: int) -> void:
	if index == 16:
		get_tree().change_scene_to_file("res://data/dialogue/ending.tscn")
		Music.play_file(Music.MUS_END)
		return
	
	if map != null:
		map.map_changed.disconnect(_on_map_changed)
		remove_child(map)
		map.queue_free()
	var path := "res://data/maps/map%s.tscn" % index
	map = load(path).instantiate()
	add_child(map)
	map.map_changed.connect(_on_map_changed)
	steps = map.steps
	player.position = map.map_to_local(map.initial_position)
	match index:
		0, 1, 2, 3:
			player.texture = preload("res://assets/img/pebble/pebble_b.png")
			frame.texture = preload("res://assets/img/ui/frame/frame_b.png")
			steps_icon.texture = preload("res://assets/img/ui/icons/pebble/pebble_b.png")
			level_icon.texture = preload("res://assets/img/ui/icons/box/box_b.png")
			steps_label.add_theme_color_override("font_color", BLUE_FG_COLOR)
			level_label.add_theme_color_override("font_color", BLUE_FG_COLOR)
			Music.play_file(Music.MUS_OW1)
		4, 5, 6, 7:
			player.texture = preload("res://assets/img/pebble/pebble_y.png")
			frame.texture = preload("res://assets/img/ui/frame/frame_y.png")
			steps_icon.texture = preload("res://assets/img/ui/icons/pebble/pebble_y.png")
			level_icon.texture = preload("res://assets/img/ui/icons/box/box_y.png")
			steps_label.add_theme_color_override("font_color", YELLOW_FG_COLOR)
			level_label.add_theme_color_override("font_color", YELLOW_FG_COLOR)
			Music.play_file(Music.MUS_OW1)
		8, 9, 10, 11:
			player.texture = preload("res://assets/img/pebble/pebble_g.png")
			frame.texture = preload("res://assets/img/ui/frame/frame_g.png")
			steps_icon.texture = preload("res://assets/img/ui/icons/pebble/pebble_g.png")
			level_icon.texture = preload("res://assets/img/ui/icons/box/box_g.png")
			steps_label.add_theme_color_override("font_color", GREEN_FG_COLOR)
			level_label.add_theme_color_override("font_color", GREEN_FG_COLOR)
			Music.play_file(Music.MUS_OW2)
		12, 13, 14, 15:
			player.texture = preload("res://assets/img/pebble/pebble_r.png")
			frame.texture = preload("res://assets/img/ui/frame/frame_r.png")
			steps_icon.texture = preload("res://assets/img/ui/icons/pebble/pebble_r.png")
			level_icon.texture = preload("res://assets/img/ui/icons/box/box_r.png")
			steps_label.add_theme_color_override("font_color", RED_FG_COLOR)
			level_label.add_theme_color_override("font_color", RED_FG_COLOR)
			Music.play_file(Music.MUS_OW2)
	level_label.text = str(Data.level)


func check_direction(direction: Player.Direction) -> Vector2i:
	var tile_pos := map.local_to_map(player.position)
	match direction:
		Player.Direction.LEFT:
			tile_pos.x -= 1
		Player.Direction.RIGHT:
			tile_pos.x += 1
		Player.Direction.UP:
			tile_pos.y -= 1
		Player.Direction.DOWN:
			tile_pos.y += 1
	
	var data = map.get_cell_tile_data(tile_pos)
	if not data or data.get_custom_data("solid"):
		return Vector2i(-1, -1)
	return tile_pos
