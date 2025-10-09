extends AudioStreamPlayer

const MUS_TITLE = preload("res://assets/audio/music/title.ogg")
const MUS_OW1 = preload("res://assets/audio/music/overworld1.ogg")
const MUS_OW2 = preload("res://assets/audio/music/overworld2.ogg")
const MUS_END = preload("res://assets/audio/music/end.ogg")


func play_file(file: AudioStream) -> void:
	if file != stream:
		stream = file
		play()
