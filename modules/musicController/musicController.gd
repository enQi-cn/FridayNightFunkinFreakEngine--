extends CanvasLayer

signal finished()
@onready var audios_players: Array[AudioStreamPlayer] = [$"Inst",$"Voices"]
var queue_list: PackedStringArray = []
var playing_song := "Menu"
var display_song := "Menu"
var playing := false
var is_game_song := false

var page_beats := 4
var page_beated_beats := 0
var hit_section := false
var gf_section := false
var beats := 0
var steps := 0
var page := 0: # one page_beats as a page
	set = change_page 
var page_length := 0

var delay := 0.0
var cur_bpm := 0.0
var playing_pos := 0.0
var step_target := 0.0
var beat_target :=  0.0
var next_beat_target := 0.0
var last_step := 0.0
var last_beat := 0.0
var song_length := 0.0

signal change_new_bpm
signal each_step(int)
signal each_beat(int)
signal each_two_beat(int)
signal each_four_beat(int)

func _ready() -> void:
	audios_players[0].finished.connect(finished.emit)
	finished.connect(_check_queue_list)

func _check_queue_list() -> void:
	if queue_list.size() >= 1:
		if display_song == queue_list[0]:
			queue_list.remove_at(0)
		if queue_list.size() >= 1:
			
			playing_song = queue_list[0]
			SceneSwitcher.change_scene(Assets.game_path, true)
		else :
			SceneSwitcher.cut_back_scene()

func _reset() -> void:
	if is_game_song:
		hit_section = Game.song_json.sections.pages[0].H_SEC; gf_section = Game.song_json.sections.pages[0].GF_SEC
	page = 0
	page_beated_beats = 0
	beats = 0
	steps = 0
	last_beat = 0.0
	last_step = 0.0
	step_target = bpm_beats_length(cur_bpm,0.25)
	beat_target = bpm_beats_length(cur_bpm,1)
	next_beat_target = bpm_beats_length(cur_bpm,2)

func _process(_delta: float) -> void:
	delay = Game.settings.delay
	for audios_player in audios_players:
		if not playing:
			audios_player.stop()
	if playing:
		playing_pos = audios_players[0].get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency() + delay 
		playing_pos = clamp(playing_pos, 0.0, song_length)
		while playing_pos >= beat_target:
			beats += 1
			page_beated_beats += 1
			last_beat = beat_target
			if (page_beated_beats % page_beats) == 0: 
				page += 1
				page_beated_beats -= page_beats
				each_four_beat.emit(beats)
			if (beats % 2) == 0:
				next_beat_target += bpm_beats_length(cur_bpm, 2)
				each_two_beat.emit(beats)
			beat_target += bpm_beats_length(cur_bpm, 1)
			each_beat.emit(beats)
		while playing_pos >= step_target:
			steps += 1
			last_step = step_target
			step_target += bpm_beats_length(cur_bpm, 0.25)
			each_step.emit(steps)

func queue_list_set(list: PackedStringArray) -> void:
	queue_list = list
	playing_song = list[0]

func is_story_mode() -> bool:
	return (queue_list.size() >= 1)

func start_new_song(song_name: String, change_bpm: bool = true, bpm: float = 102.0):
	var audios:Array = Assets.get_song_audios(song_name)
	playing_pos = 0.0
	playing_song = song_name
	audios_players[0].stream = audios[0]
	audios_players[1].stream = audios[1]
	song_length = audios[0].get_length()
	is_game_song = change_bpm
	if is_game_song:
		Assets.get_song(song_name)
		page_length = len(Game.song_json.sections)
	if change_bpm:
		page = 0
	else :
		cur_bpm = bpm
	
	display_song = Game.song_json.get("song", {}).get("name", "NONE") if  Game.song_json.get("song", {}).has("name") else song_name
	_reset()
	print("Music: start new song")

func play_from_pos(pos: float = 0.0, play_audio: bool = true):
	playing_pos = pos
	playing = play_audio
	if playing: for per_player in audios_players: per_player.play(pos)

func stop_playing():
	playing = false; for per_player in audios_players: per_player.stop()

func change_page(new_page: int = 0):
	if is_game_song and (new_page < Game.song_json.sections.pages.size()):
		page = new_page
		var _this_page:Dictionary = Game.song_json.sections.pages[new_page]
		page_beats = _this_page.BEATS if _this_page.has("BEATS") else 4
		hit_section = _this_page.H_SEC
		gf_section = _this_page.GF_SEC
		if is_game_song:
			if Game.song_json.sections.pages[new_page].C_BPM:
				cur_bpm = _this_page.BPM
				change_new_bpm.emit()
				print("Music: change bpm " + str(cur_bpm))
			else :
				cur_bpm = Game.song_json.song.bpm

func bpm_beats_length(get_bpm: float, get_beats: float) -> float:
	return (60.0/get_bpm)*get_beats
