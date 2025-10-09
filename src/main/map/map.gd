class_name Map
extends TileMapLayer

signal map_changed

@export var initial_position: Vector2i
@export var steps: int

var volatiles := Dictionary()

func _ready() -> void:
	volatiles["ci_btn"] = Array()
	for i in 9:
		for j in 8:
			var pos := Vector2i(i, j)
			match get_cell_atlas_coords(pos):
				Vector2i(1, 3):
					volatiles["ci_btn"].append(pos)
				Vector2i(2, 1):
					volatiles["sq_1"] = pos
				Vector2i(2, 2):
					volatiles["tr_1"] = pos
				Vector2i(2, 3):
					volatiles["ci_1"] = pos
				Vector2i(3, 1):
					volatiles["sq_2"] = pos
				Vector2i(3, 3):
					volatiles["ci_2"] = pos


func update(new_pos: Vector2i) -> void:
	var cell_changed := false
	for btn in volatiles["ci_btn"]:
		if get_cell_atlas_coords(btn) == Vector2i(0, 3):
			set_cell(btn, get_source_id(), Vector2i(1, 3))
			cell_changed = true
	
	var atlas_coords := get_cell_atlas_coords(new_pos)
	match atlas_coords:
		Vector2i(1, 1):
			set_cell(new_pos, get_source_id(), Vector2i(0, 1))
			cell_changed = true
			if volatiles.has("sq_1"):
				if get_cell_atlas_coords(volatiles["sq_1"]) == Vector2i(2, 1):
					set_cell(volatiles["sq_1"], get_source_id(), Vector2i(3, 1))
				else:
					set_cell(volatiles["sq_1"], get_source_id(), Vector2i(2, 1))
			if volatiles.has("sq_2"):
				if get_cell_atlas_coords(volatiles["sq_2"]) == Vector2i(2, 1):
					set_cell(volatiles["sq_2"], get_source_id(), Vector2i(3, 1))
				else:
					set_cell(volatiles["sq_2"], get_source_id(), Vector2i(2, 1))
		Vector2i(1, 2):
			set_cell(new_pos, get_source_id(), Vector2i(0, 2))
			cell_changed = true
			if volatiles.has("tr_1"):
				set_cell(volatiles["tr_1"], get_source_id(), Vector2i(3, 2))
		Vector2i(1, 3):
			set_cell(new_pos, get_source_id(), Vector2i(0, 3))
			cell_changed = true
			if volatiles.has("ci_1"):
				if get_cell_atlas_coords(volatiles["ci_1"]) == Vector2i(2, 3):
					set_cell(volatiles["ci_1"], get_source_id(), Vector2i(3, 3))
				else:
					set_cell(volatiles["ci_1"], get_source_id(), Vector2i(2, 3))
			if volatiles.has("ci_2"):
				if get_cell_atlas_coords(volatiles["ci_2"]) == Vector2i(2, 3):
					set_cell(volatiles["ci_2"], get_source_id(), Vector2i(3, 3))
				else:
					set_cell(volatiles["ci_2"], get_source_id(), Vector2i(2, 3))
	
	if cell_changed:
		map_changed.emit()


func get_source_id() -> int:
	return tile_set.get_source_id(floori(Data.level / 4.0))
