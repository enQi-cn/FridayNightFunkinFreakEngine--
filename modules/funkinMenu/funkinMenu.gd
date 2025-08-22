@tool
class_name FunkinMenu extends Node2D


signal open_list()
signal close_list()
signal view_selection(Dictionary)
signal open_selection(Dictionary)

@export var show_background: bool = true:
	set = _change_background
@export var pause_game: bool = false
@export var choosed_option: int = 0
@export var font_size: int = 80
@onready var text: Label = $"Ui/Label"
const lerp_speed: float = 10.0
const text_format: String = "Song: {SongName}\nDifficulty: {Difficulty}\nBotPlay: {Botplay}"
var lerp_pos: float = 0.0
var pos_offset: float = 0
var pos_scale: float = 1
var font := preload(Assets.freeplay_font)

var icons: Array = [preload("res://assets/images/icons/icon-face.png")]
var show_list: Dictionary = {
	"options":[
	{
		"name":"TEST0",
		"icon":"face",
		"song":"none"
	}
]}

func _ready() -> void:
	if not Engine.is_editor_hint():
		destory_list()
		self.view_selection.connect(_view_selection)
		self.open_selection.connect(_open_selection)

func _process(delta: float) -> void:
	choosed_option = clamp(choosed_option, 0, len(show_list.options)-1)
	lerp_pos = lerp(lerp_pos,float(choosed_option), delta*lerp_speed)
	pos_offset = lerp(pos_offset, 0.0, delta * lerp_speed)
	pos_scale = lerp(pos_scale, 1.0, delta * lerp_speed)
	queue_redraw()

func create_list(new_list:Dictionary) -> void:
	choosed_option = 0
	_update_info()
	if pause_game:
		get_tree().paused = true
	show_list = new_list
	icons.clear()
	for option in new_list.options:
		if option.has("icon"):
			icons.append( Assets.get_icon(option.icon) )
		else :
			icons.append( null )
	lerp_pos = -5.0
	pos_offset = -480.0
	pos_scale = 0
	
	show()
	set_process(true)
	open_list.emit()

func destory_list() -> void:
	if pause_game:
		get_tree().paused = false
	hide()
	set_process(false)
	close_list.emit()

func _draw() -> void:
	var choosed_index: int = 0
	var choosed_offset: float = 0
	for option in show_list.options:
		choosed_offset = float(choosed_index) - lerp_pos
		
		var text_suffix: String = option.suffix if option.has("suffix") else ""
		var font_length: Vector2 = font.get_multiline_string_size(option.name + text_suffix ,HORIZONTAL_ALIGNMENT_LEFT, -1, font_size) * Vector2.RIGHT
		var draw_real_pos: Vector2 = Vector2(choosed_offset * 20,choosed_offset * (156 * pos_scale) + pos_offset)
		var color: Color = Color.WHITE
		if (choosed_index - choosed_option) != 0:
			color = Color(1, 1, 1, 0.5)
		
		if option.has("name"):
			draw_set_transform(draw_real_pos ,0 ,Vector2.ONE)
			draw_string(font, Vector2.ZERO, option.name+text_suffix, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
		if option.has("icon"):
			draw_set_transform((draw_real_pos+font_length+Vector2(0,-55)), 0, Vector2.ONE)
			draw_texture_rect(icons[choosed_index], Rect2(0,0,150,150), true, color)
		choosed_index += 1

func _input(event: InputEvent) -> void:
	if visible:
		var selection:Dictionary = show_list.options[choosed_option]
		if event.is_action_pressed("key_up") or event.is_action_pressed("key_up_arrow") or event.is_action_pressed("key_up_m"):
			choosed_option -= 1
			change_pos()
		elif event.is_action_pressed("key_down") or event.is_action_pressed("key_down_arrow") or event.is_action_pressed("key_down_m"):
			choosed_option += 1
			change_pos()
		choosed_option = wrapi(choosed_option, 0, len(show_list.options))
		if selection.has("backColor"):
			var tween_color:Color = Color(selection.backColor.r,
			selection.backColor.g,
			selection.backColor.b)
			var tweener:Tween = get_tree().create_tween().set_trans(Tween.TRANS_SINE)
			tweener.tween_property($"Background","modulate",tween_color,1)
		
		if event.is_action_pressed("key_space"):
			view_selection.emit(selection)
		if event.is_action_pressed("key_enter"):
			open_selection.emit(selection)

func _view_selection(selection: Dictionary) -> void:
	if selection.has("song"):
		MusicController.start_new_song(selection.song)
		MusicController.play_from_pos()

func _open_selection(selection: Dictionary) -> void:
	if selection.has("openScene"):
		SceneSwitcher.change_scene(selection.openScene)
	if selection.has("song"):
		set_process_input(false)
		MusicController.playing_song = selection.song
		SceneSwitcher.change_scene(Assets.game_path)
	if selection.has("event"):
		match selection.event:
			"RESUME":
				destory_list()
			"RESTARTSONG":
				MusicController.stop_playing()
				SceneSwitcher.change_scene( Assets.game_path , true)
			"EXITTOMENU":
				MusicController.stop_playing()
				SceneSwitcher.change_scene( Assets.freeplay_path )
			"BOTPLAY":
				Game.botplay = not Game.botplay
				_update_info()

func _update_info() -> void:
	text.text = text_format.format({
			"SongName": MusicController.display_song,
			"Difficulty": Game.song_difficulty,
			"Botplay": str(Game.botplay).to_upper()
		})
	text.position.y -= 200
	text.modulate = Color.TRANSPARENT
	var tweener := get_tree().create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tweener.tween_property(text, "position:y", 0.0, 1.0)
	tweener.tween_property(text, "modulate", Color.WHITE, 1.0)

func _change_background(new_value:bool) -> void:
	show_background = new_value
	$"Background".set_visible(show_background)

func change_pos() -> void:
	$"Click".play()
