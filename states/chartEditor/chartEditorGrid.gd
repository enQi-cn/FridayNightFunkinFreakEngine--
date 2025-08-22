class_name EditorGrid
extends Node2D

@export var dad_icon: Texture2D
@export var bf_icon: Texture2D
@export var gf_icon: Texture2D
@export var null_icon: Texture2D
@export var inst_player: AudioStreamPlayer
@export var voices_player: AudioStreamPlayer
@export var special_key_lineEdit: LineEdit
@export var event_tracks_lineEdit: LineEdit
@export var is_hit_section: CheckButton
@export var is_gf_section: CheckButton
@export var tracks_range: SpinBox

@export var debug_label: Label
@export var editing_song: String = "bopeebo"
@export var font: Font

const Info: String = "Page: %s,\nBpm: %s,\nPageBeats: %s,\nPageStart: %s,\nPageEnd: %s\n\nHitSection: %s,\nGfSection: %s,"
const GridSize: Vector2 = Vector2(40, 40)
const GridOne: Color = Color8(231,230,230)
const GridTwo: Color = Color8(217,213,213)
var mouse_pos: Vector2 = Vector2.ZERO
var is_playing: bool = false
var playing_pos: float = 0.0

var cur_file: Dictionary = {}
var cur_sections: Dictionary = {}
var cur_section: Dictionary = {}
var note_table: Dictionary = {}

var drawing_pages:int = 3
var drawing_h: int = 8
var drawing_scale: float = 1.0
var drawing_offset_percent: float = 0.0

var page: int = 0:
	set = _page_changed
var page_length_pxiel: float = 0.0
var page_length_steps: int = 16
var page_start: float = 0.0
var page_end: float = 0.0
var page_beats: int = 4

func _reset_note_table() -> void:
	note_table = {
		"note": [
			Assets.note_frames.get_frame_texture("left", 0),
			Assets.note_frames.get_frame_texture("down", 0),
			Assets.note_frames.get_frame_texture("up", 0),
			Assets.note_frames.get_frame_texture("right", 0),
		],
		"hold": [
			Assets.note_frames.get_frame_texture("left", 1),
			Assets.note_frames.get_frame_texture("down", 1),
			Assets.note_frames.get_frame_texture("up", 1),
			Assets.note_frames.get_frame_texture("right", 1),
		],
		"hold_end": [
			Assets.note_frames.get_frame_texture("left", 2),
			Assets.note_frames.get_frame_texture("down", 2),
			Assets.note_frames.get_frame_texture("up", 2),
			Assets.note_frames.get_frame_texture("right", 2),
		]
	}

func _ready() -> void:
	Assets.note_frames = preload("res://assets/shared/images/notes/Note_assets.res")
	_reset_note_table()
	is_hit_section.button_up.connect(_change_hit_section)
	is_gf_section.button_up.connect(_change_gf_section)
	event_tracks_lineEdit.text_submitted.connect(_change_event_tracks)
	tracks_range.value_changed.connect(_change_tracks)
	editing_song = MusicController.display_song.to_lower()
	var song_audios: Array = Assets.get_song_audios(editing_song)
	MusicController.stop_playing()
	cur_file = Assets.get_song(editing_song)
	inst_player.stream = song_audios[0]
	voices_player.stream = song_audios[1]
	cur_sections = cur_file.sections
	drawing_h = cur_file.setting.get("tracks", 8)
	page = 0
	page_end = get_page_length()

func _change_hit_section() -> void:
	cur_section.H_SEC = is_hit_section.button_pressed

func _change_gf_section() -> void:
	cur_section.GF_SEC = is_gf_section.button_pressed

func _change_event_tracks(new_text: String) -> void:
	var t_tracks: PackedStringArray = new_text.split(",", false)
	var tracks: Array = []
	for num in t_tracks:
		if num.is_valid_float():
			tracks.append(float(num)-1.0)
		else :
			event_tracks_lineEdit.text = "!!WRONG!!"
			return
	cur_file.setting.event_tracks = tracks

func _change_tracks(value: float) -> void:
	cur_file.setting.tracks = int(value)
	drawing_h = value

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("key_left_arrow"):
		position.x += 160
	elif Input.is_action_just_pressed("key_right_arrow"):
		position.x -= 160
	if Input.is_action_just_pressed("key_back"):
		SceneSwitcher.cut_back_scene()
	if Input.is_action_just_pressed("key_space"):
		is_playing = not is_playing
		if is_playing:
			inst_player.play(playing_pos)
			voices_player.play(playing_pos)
		else :
			inst_player.stop()
			voices_player.stop()
	if cur_sections.notes[page].size() > 0:
		if Input.is_action_just_pressed("key_e"):
			cur_sections.notes[page][-1].TONE += get_page_step() * 0.5
		elif Input.is_action_just_pressed("key_q"):
			cur_sections.notes[page][-1].TONE -= get_page_step() * 0.5
			if cur_sections.notes[page][-1].TONE <= 0:
				cur_sections.notes[page][-1].TONE = 0
	if not is_playing:
		if not Input.is_action_pressed("key_shift"):
			if Input.is_action_just_pressed("key_up_m"):
				playing_pos -= get_page_step()
			elif Input.is_action_just_pressed("key_down_m"):
				playing_pos += get_page_step()
		else :
			if Input.is_action_just_pressed("key_up_m"):
				playing_pos -= get_page_length()
			elif Input.is_action_just_pressed("key_down_m"):
				playing_pos += get_page_length()
			if playing_pos <= 0:
				playing_pos = 0
	else :
		playing_pos = inst_player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	playing_pos = clamp(playing_pos, 0, inst_player.stream.get_length())
	debug_label.text = Info % [page, get_page_bpm(), page_beats, page_start, page_end, cur_section.H_SEC, cur_section.GF_SEC]
	queue_redraw()

func _page_changed(_page: int) -> void:
	page = clamp(_page, 0, len(cur_sections.pages) - 1)
	cur_section = cur_sections.pages[page]
	is_hit_section.button_pressed = cur_section.H_SEC
	is_gf_section.button_pressed = cur_section.GF_SEC

func _draw() -> void:
	mouse_pos = get_viewport().get_mouse_position()
	while playing_pos >= page_end:
		page += 1
		page_start = page_end
		page_end += get_page_length()
	while playing_pos < page_start:
		page -= 1
		page_end = page_start
		page_start -= get_page_length()
	if page == 0:
		page_start = 0
		page_end = get_page_length()
	page_beats = cur_section.BEATS
	page_length_pxiel = round((page_beats * 4)*drawing_scale)*GridSize.y
	page_length_steps = int(round((page_beats * 4)*drawing_scale)*drawing_pages)
	drawing_offset_percent = (playing_pos - page_start)/ get_page_length()
	
	_draw_grid()
	if page -1 >= 0:
		_draw_note(page - 1)
	_draw_note(page)
	if page +1 < cur_sections.pages.size():
		_draw_note(page + 1)

func _draw_note(_page: int = 0) -> void:
	var notes_data = cur_sections.notes[_page]
	var note_id: int = 0
	while note_id < notes_data.size():
		var array_pos: int = notes_data[note_id].POS - 1
		var _deleted: bool = false
		var _time: float = notes_data[note_id].TIME
		var _pos: Vector2 = Vector2(array_pos*GridSize.x-10.0, ((_time - page_start)/get_page_length())*page_length_pxiel-drawing_offset_percent*page_length_pxiel-10.0)
		var _info = notes_data[note_id].EXTRA
		var _color: Color = Color.WHITE
		
		if _time < playing_pos:
			_color.a = 0.4
		
		var _tone: float = notes_data[note_id].TONE
		if (_tone > 0) and (not cur_file.setting.get("event_tracks", []).has(float(array_pos))):
			var _tone_pxiel: float = (_tone / get_page_length()) * page_length_pxiel * 4
			draw_set_transform(_pos, 0.0, Vector2.ONE * 0.257)
			var hold_texture = note_table.hold[array_pos% note_table.hold.size()]
			var hold_end_texture = note_table.hold_end[array_pos% note_table.hold_end.size()]
			draw_texture_rect(hold_texture, Rect2(Vector2(100,180), Vector2(50, _tone_pxiel-64)), true, _color)
			draw_texture(hold_end_texture, Vector2(100 , _tone_pxiel+64), _color)
		draw_set_transform(_pos, 0.0, Vector2.ONE * 0.25)
		var note_texture = note_table.note[array_pos% note_table.note.size()]
		draw_texture(note_texture, Vector2.ZERO, _color)
		if str(_info) != "0":
			draw_set_transform(_pos, 0.0, Vector2.ONE)
			draw_string(font, Vector2.ZERO, str(_info), HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color.RED)
		
		if _page == page:
			if Rect2(_pos + position + Vector2.ONE*10 , GridSize).has_point(mouse_pos):
				_color = Color.WEB_GRAY
				if Input.is_action_just_released("key_right_m"):
					remove_note(note_id)
					_deleted = true
		if not _deleted:
			note_id += 1

func _draw_grid() -> void:
	var offset_y: float = page_length_pxiel + drawing_offset_percent * page_length_pxiel
	for _draw_v in page_length_steps:
		if _draw_v % 4 == 0:
			var line_pos: Vector2 = Vector2(0,_draw_v * GridSize.y - offset_y)
			var line_pos2: Vector2 = Vector2(drawing_h*GridSize.x, _draw_v * GridSize.y - offset_y)
			draw_line(line_pos, line_pos2, Color.RED, 2.0, true)
		for _draw_h in drawing_h:
			var grid_pos: Vector2 = Vector2(_draw_h * GridSize.x, _draw_v * GridSize.y - offset_y)
			var drawing_color: Color
			if _draw_v % 2 == 0:
				drawing_color = (GridOne if _draw_h % 2 == 0 else GridTwo)
			else :
				drawing_color = (GridTwo if _draw_h % 2 == 0 else GridOne)
			if cur_file.setting.get("event_tracks", []).has(float(_draw_h)):
				drawing_color += Color.DARK_BLUE * 0.8
			
			if cur_section.H_SEC:
				if _draw_h < 4:
					drawing_color *= 0.8
			elif _draw_h > 3 and _draw_h < 8:
				drawing_color *= 0.8
			
			if Rect2(grid_pos + position, GridSize).has_point(mouse_pos):
				drawing_color = Color.WHITE
				if Input.is_action_just_released("key_left_m"):
					add_note(int((_draw_v - page_length_steps/ 2) + (8 * drawing_scale)),_draw_h)
			
			draw_rect(Rect2(grid_pos, GridSize), drawing_color)
	
	var page_icon = gf_icon if cur_section.GF_SEC else ( bf_icon if cur_section.H_SEC else dad_icon)
	var next_page_icon = null_icon
	if page+1 < cur_sections.pages.size():
		var next_section: Dictionary = cur_sections.pages[page+1]
		next_page_icon = gf_icon if next_section.GF_SEC else ( bf_icon if next_section.H_SEC else dad_icon)
	draw_set_transform(Vector2(-80,-offset_y + page_length_pxiel), 0.0, Vector2.ONE*0.4)
	draw_texture_rect(page_icon, Rect2(Vector2.ZERO, Vector2.ONE * 150), true, Color.WHITE)
	draw_set_transform(Vector2(-80,-offset_y + page_length_pxiel*2), 0.0, Vector2.ONE*0.4)
	draw_texture_rect(next_page_icon, Rect2(Vector2.ZERO, Vector2.ONE * 150), true, Color.WHITE)

func add_note(y: int = 0, x:int = 0) -> void:
	event_tracks_lineEdit.release_focus()
	special_key_lineEdit.release_focus()
	tracks_range.release_focus()
	cur_sections.notes[page].append({"EXTRA": str_to_var(special_key_lineEdit.text), "POS": x+1, "TIME": (y*get_page_step()) + page_start, "TONE": 0})

func remove_note(index: int = 0) -> void:
	cur_sections.notes[page].remove_at(index)

func get_page_bpm() -> float:
	if cur_section.C_BPM:
		return cur_section.BPM
	return cur_file.song.bpm

func get_page_length() -> float:
	return MusicController.bpm_beats_length(get_page_bpm(), cur_section.BEATS)

func get_page_step() -> float:
	return MusicController.bpm_beats_length(get_page_bpm(), 0.25) / drawing_scale
