extends Node2D
class_name FreeplayState

func _ready():
	$"Settings".create_list(Assets.get_song_list())
