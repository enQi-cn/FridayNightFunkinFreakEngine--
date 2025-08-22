extends Control

@export var save: Button
@export var chart_grid: EditorGrid

func _ready() -> void:
	save.button_up.connect(_save)

func _save() -> void:
	Assets.save_json("res://assets/songs/%s/%s.json"%[chart_grid.editing_song, chart_grid.editing_song], chart_grid.cur_file)
