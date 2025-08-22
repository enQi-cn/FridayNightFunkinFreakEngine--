extends Node

func _ready() -> void:
	var freak_dic := FormaterFactory.PeKeToFeOld.fetch_format_song_json(Assets.get_json("res://assets/songs/haiku/haiku.json"))
	Assets.save_json("res://assets/songs/haiku/haiku1.json", FormaterFactory.FeOldToFeNew.fetch_json_from_freak(freak_dic))
	#var dic = Assets.get_json("res://assets/data/songs/87/87.json")
	#Assets.save_json("res://assets/data/songs/87/87.json", dic)
