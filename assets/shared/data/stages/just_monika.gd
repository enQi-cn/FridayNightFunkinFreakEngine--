extends Node2D

@export var desk_000: Sprite2D
@export var desk_001: Sprite2D
@export var chairs: Sprite2D
@export var bg: Sprite2D
@export var shadows: Sprite2D
@export var desk_000_image: Texture2D
@export var desk_001_image: Texture2D
@export var chairs_image: Texture2D
@export var bg_image: Texture2D
@export var shadows_image: Texture2D

var window_position: Vector2
var window_size: Vector2

func _ready() -> void:
	set_process(false)
	print("event_settled")
	var funkin_event: FunkinEvent = FunkinEvent.new()
	add_child(funkin_event)
	funkin_event.event_triggered.connect(_events)

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.keycode == KEY_G:
			MusicController.audios_players.map(func(au: AudioStreamPlayer): au.play(82.0))

func _events(varibles) -> void:
	match varibles:
		"GAME_SCRIPT_CHANGED":
			Game.players.dad.character_state = "_alt"
			Game.players.gf.character_state = "_alt"
			Game.players.bf.modulate = Color("ffb0b0")
			bg.texture = bg_image
			desk_000.texture = desk_000_image
			desk_001.texture = desk_001_image
			chairs.texture = chairs_image
			shadows.texture = shadows_image
			#maximize_screen()

func _process(_delta: float) -> void:
	get_window().position = Vector2i(window_position)
	get_window().size = Vector2i(window_size)

func maximize_screen() -> void:
	window_position = Vector2(get_window().position)
	window_size = Vector2(get_window().size)
	set_process(true)
	var T := create_tween().set_parallel()
	T.tween_property(self, "window_position", Vector2(DisplayServer.get_display_safe_area().position), 3.0)
	T.tween_property(self, "window_size", Vector2(DisplayServer.get_display_safe_area().size), 3.0)
