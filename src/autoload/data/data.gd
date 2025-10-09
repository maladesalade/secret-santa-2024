extends Node

var level: int = 0

var elapsed: float = 0
var elapsing: bool = false


func _process(delta: float) -> void:
	if elapsing:
		elapsed += delta
