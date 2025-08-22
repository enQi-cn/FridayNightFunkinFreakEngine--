@tool
class_name FunkinNote extends Sprite2D

signal note_clicked()
signal hold_pressed()

signal note_inited() 
signal hold_inited()
signal hold_ended()
signal note_missed(Array)

@export var plus_health = 5.0
@export var bot_note: bool = true:
	set = _bot_host
@export var track: int = 0
@export var player: StringName = &"bf"
@export var playing_anim: StringName = &"idle":
	set = _play_anim
@export var tap_key: StringName = &"key_none"
@export var tap_anim: StringName = &"idle"
@export var skin: StringName = "left":
	set = _change_skin
@onready var anim_player: AnimationPlayer = $"AnimationPlayer" #动画播放器

var note_sprites: Dictionary = {} #储存note精灵的地方
var hold_sprites: Dictionary = {} #储存hold精灵的地方
var notes: Dictionary = {}        #储存note信息的地方
var holds: Dictionary = {}        #储存hold信息的地方

var cache_notes: Array[float]     #需要删除的note
var catch_holds: Array[float]     #需要删除的hold

var miss_note_func: Callable = func(): Game.rating_acc.check_score(999.0, true); Game.health -= plus_health * Game.health_scale
var score_note_func: Callable = func(): if !bot_note: Game.health += plus_health * Game.health_scale
var miss_hold_func: Callable = func(): Game.health -= plus_health * Game.health_scale_tone
var score_hold_func: Callable = func(): if !bot_note: Game.health += plus_health * Game.health_scale_tone

@export var sick_range: ColorRect
@export var good_range: ColorRect
@export var bad_range: ColorRect

func _init( new_bot_note:bool = true, new_track:int = 0, new_skin:StringName = "left", new_player:StringName = "bf", new_tap_anim:StringName = "idle", new_tap_key:StringName = "key_none" ) -> void:
	bot_note = new_bot_note
	track = new_track
	skin = new_skin
	player = new_player
	tap_anim = new_tap_anim
	tap_key = new_tap_key

func _ready() -> void:
	playing_anim = &"idle"
	

func _find_min_note() -> float:
	var note_time:float = MusicController.song_length + 1.0
	if len(notes) != 0 :
		for per_note in notes.keys():
			if abs(per_note - MusicController.playing_pos) < abs(note_time - MusicController.playing_pos):
				note_time = per_note
	return note_time

func _free_mem() -> void:
	while cache_notes.size() > 0:
		_free_note( cache_notes.pop_back() )
	while catch_holds.size() > 0:
		_free_hold( catch_holds.pop_back() )

func _set_ratting_range() -> void:
	sick_range.position.y = Game.click_range*-0.2 * 400 * Game.song_speed * 0.5
	sick_range.size.y = Game.click_range*0.2 * 400 * Game.song_speed
	good_range.position.y = Game.click_range*-0.4 * 400 * Game.song_speed * 0.5
	good_range.size.y = Game.click_range*0.4 * 400 * Game.song_speed
	bad_range.position.y = Game.click_range*-0.6 * 400 * Game.song_speed * 0.5 
	bad_range.size.y = Game.click_range*0.6 * 400 * Game.song_speed

func _bot_host( new_settings: bool ) -> void:
	bot_note = new_settings
	if bot_note:
		tap_key = "key_none"

func _change_skin(new_skin: StringName) -> void:
	skin = new_skin
	_play_anim("idle")

func _player_play_anim(_player: String, _anim: String = "idle") -> void:
	if Game.players.has(_player):
		Game.players[_player].playing_anim = _anim

func _play_anim(_anim: StringName) -> void:
	if anim_player != null:
		playing_anim = _anim
		if anim_player.get_animation_list().has("Notes/%s-%s" % [skin, _anim]):
			anim_player.play("Notes/%s-%s" % [skin, _anim])
			anim_player.seek(0.0,true)

func _process_notes() -> void:
	for note_time in notes.keys():
		var note_delay:float = note_time - MusicController.playing_pos
		(note_sprites[note_time]as Sprite2D).position.y = ( note_delay ) * 400 * Game.song_speed
		(note_sprites[note_time]as Sprite2D).position.y = ( note_delay ) * 400 * Game.song_speed
		
		if ( bot_note or Game.botplay ):
			if note_delay <= 0.0 :
				playing_anim = &"tap"
				note_event(note_time, false)
				if not bot_note:
					Game.rating_acc.check_score(0.0, true)
				_throw(note_time)
				note_clicked.emit( notes[note_time].EXTRA )
		
		if note_delay < Game.out_range:
			note_event(note_time, true)
			_throw(note_time)
			note_missed.emit( notes[note_time].EXTRA )

func _process_holds() -> void:
	var key_taped:bool = Input.is_action_pressed(tap_key) or Input.is_action_pressed(tap_key + "_arrow")
	for note_time in holds.keys():
		var _sprite: Sprite2D = hold_sprites[note_time]
		var _data: Dictionary = holds[note_time]
		var _time: float = _data.HOLD_TIME
		var _length: float = _data.TONE
		var _delay: float = note_time - MusicController.playing_pos
		
		if key_taped or Game.botplay or bot_note:
			if _delay <= 0:
				_time = MusicController.playing_pos
				_delay = 0.0
				if ( not _data.HOLD_PASSED ):
					_data.HOLD_PASSED = true
					if Game.botplay or bot_note or key_taped:
						playing_anim = &"hold"
		
		_sprite.position.y = ( _delay ) * 400 * Game.song_speed
		if Game.settings.hold_style != SettingsRecord.HoldScrollStyle.KE:
			_sprite.region_rect.size.y = 64 * ( 1 - abs( ( _time - note_time ) / _length ) )
			_sprite.region_rect.position.y = ( 64 - _sprite.region_rect.size.y )
		
		if _data.CONNECT: 
			_sprite.scale.y = ((_length / 0.16) * Game.song_speed)
		else :
			_sprite.scale.y = (Game.take_symbol(Game.song_speed))
		
		if (abs(_sprite.region_rect.position.y) >= 64 and _sprite.visible) or (Game.settings.hold_style == SettingsRecord.HoldScrollStyle.KE and _delay <= 0):
			if not _data.CONNECT:
				hold_ended.emit(&"hold_splashes")
				if Game.botplay or bot_note: 
					playing_anim = &"tap"
				elif key_taped: 
					playing_anim = &"hold"
			hold_event(note_time, false)
			hold_pressed.emit(_sprite, _data)
			_throw(note_time, true)
		
		elif _delay <= Game.out_range - _length:
			hold_event(note_time, true)
			_throw(note_time, true)


func _input(event: InputEvent) -> void:
	if not Engine.is_editor_hint():
		if event is InputEventKey and not Game.botplay:
			var min_note_time:float = _find_min_note()
			var key_pressed:bool = event.is_action_pressed(tap_key) or event.is_action_pressed(tap_key+"_arrow") #是否摁下了按键
			var note_in_range:bool = min_note_time <= MusicController.song_length and ( min_note_time - MusicController.playing_pos ) < Game.click_range #是否有note可以被点击
			
			if key_pressed: 
				if note_in_range:
					playing_anim = &"hold"
					var delay:float = min_note_time - MusicController.playing_pos
					note_event(min_note_time, false)
					Game.rating_acc.check_score(delay, true)
					note_sprites[min_note_time].hide()
					_throw(min_note_time)
					note_clicked.emit( notes[min_note_time].EXTRA )
				else :
					playing_anim = &"ghost-tap"
			if event.is_action_released(tap_key) or event.is_action_released(tap_key+"_arrow"):
				playing_anim = &"idle"


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		_process_notes()
		_process_holds()
		call_deferred(&"_free_mem")
		call_deferred(&"_set_ratting_range")

func _create_hold_sprite(_time:float, _tone:float, _extra = null) -> Array:
	var _hold_pack:Array = [[],[]]
	var _connect_beat:float = MusicController.bpm_beats_length(MusicController.cur_bpm, 0.25)
	var _end_moment:float = _time+_tone
	var _start_time:float = _time
	var _end_length:float = (64.0/(Game.song_speed*400))
	var _end_start:float = (_end_moment-_end_length)
	var _loop_times:int = floor((_end_moment - _time)/_connect_beat)-1
	
	if _loop_times < 0:
		_loop_times = 0 
	
	for _loop in _loop_times:
		var _connect_piece:Sprite2D = _new_hold_sprite(true)
		add_child(_connect_piece)
		hold_sprites[_start_time] = _connect_piece
		holds[_start_time] = _create_hold_note(_start_time, _connect_beat, true, _extra)
		_hold_pack[0].push_back(_start_time)
		_hold_pack[1].push_back(hold_sprites[_start_time])
		_start_time += _connect_beat
	
	var connect_1_length:float = (_end_start - _start_time)
	if connect_1_length > 0:
		var _connect_piece_1:Sprite2D = _new_hold_sprite(true)
		add_child(_connect_piece_1)
		hold_sprites[_start_time] = _connect_piece_1
		holds[_start_time] = _create_hold_note(_start_time, connect_1_length, true, _extra)
		_hold_pack[0].push_back(_start_time)
		_hold_pack[1].push_back(hold_sprites[_start_time])
	var _end_piece:Sprite2D = _new_hold_sprite(false)
	add_child(_end_piece)
	hold_sprites[_end_start] = _end_piece
	holds[_end_start] = _create_hold_note(_end_start, _end_length, false, _extra)
	_hold_pack[0].push_back(_end_start)
	_hold_pack[1].push_back(hold_sprites[_end_start])
	return _hold_pack

func _new_hold_sprite(connect_piece:bool = false) -> Sprite2D:
	var new_sprite: Sprite2D = Sprite2D.new()
	new_sprite.texture = Assets.note_frames.get_frame_texture(skin ,1 if connect_piece else 2)
	new_sprite.material = self.material
	new_sprite.modulate = Color(1.0, 1.0, 1.0, 0.5)
	new_sprite.z_index = -1 if Game.settings.hold_style == SettingsRecord.HoldScrollStyle.FE else 0
	new_sprite.centered = false
	new_sprite.region_enabled = true
	new_sprite.position.y = 9999
	new_sprite.region_rect = Rect2(0, 0, 50, 64)
	new_sprite.offset.x = -25
	return new_sprite

func _create_tap_sprite(_time:float, _tone:float, _extra = null) -> Sprite2D:
	var new_sprite:Sprite2D = Sprite2D.new()
	new_sprite.material = self.material
	new_sprite.position.y = 9999
	new_sprite.texture = Assets.note_frames.get_frame_texture(skin ,0)
	add_child(new_sprite)
	note_sprites[_time] = new_sprite
	notes[_time] = _create_tap_note(_time, _extra,)
	return new_sprite


func _create_tap_note( _time:float, _extra = null) -> Dictionary:
	return {
		"TIME": _time,
		"EXTRA": _extra,
		}

func _create_hold_note( _time:float, _tone:float = 0.0, _is_piece: bool = false, _extra = null ) -> Dictionary:
	return {
		"CONNECT": _is_piece,
		"TIME": _time,
		"EXTRA": _extra,
		"HOLD_TIME": _time,
		"HOLD_PASSED": false,
		"TONE": _tone,
		}


func _throw( note_time:float, is_hold:bool = false ) -> void:
	if is_hold and ! catch_holds.has(note_time):
		hold_sprites[note_time].hide()
		catch_holds.append(note_time)
	elif ! is_hold and ! cache_notes.has(note_time):
		note_sprites[note_time].hide()
		cache_notes.append(note_time)

func _free_note( time:float ) -> void:
	note_sprites[time].queue_free()
	note_sprites.erase(time)
	notes.erase(time)

func _free_hold( time:float ) -> void:
	hold_sprites[time].queue_free()
	hold_sprites.erase(time)
	holds.erase(time)

func set_skin(new_skin: AnimationLibrary, reset: bool = true) -> void:
	if reset:
		hframes = 1
		vframes = 1
		frame = 0
	for lib in anim_player.get_animation_library_list():
		anim_player.remove_animation_library(lib)
	anim_player.add_animation_library(&"Notes", new_skin)
	anim_player.play(&"Notes/RESET")
	playing_anim = &"idle"

func add_note(_t:float = 0.0, _to:float = 0.0, _e = null) -> void:
	if _to > 0:
		hold_inited.emit(_create_hold_sprite(_t, _to, _e), _e)
	note_inited.emit(_t, _create_tap_sprite(_t, _to, _e), _e)

func note_event(time: float, timeout: bool = false) -> void:
	if str(notes[time].EXTRA) == "gf_note" or (MusicController.gf_section and player != "bf"):
		if timeout: miss_note_func.call()
		else : _player_play_anim("gf", tap_anim); score_note_func.call()
		return
	if str(notes[time].EXTRA) == "no_anim_note":
		score_note_func.call()
		return
	if str(notes[time].EXTRA) == "hurt_note":
		Game.health -= plus_health * Game.health_scale
		return
	if timeout: miss_note_func.call()
	elif str(notes[time].EXTRA) == "0.0": _player_play_anim(player, tap_anim); score_note_func.call()


func hold_event(time: float, timeout: bool = false) -> void:
	if str(holds[time].EXTRA) == "gf_note" or (MusicController.gf_section and player != "bf"):
		if timeout: Game.health -= plus_health * Game.health_scale_tone
		else : _player_play_anim("gf", tap_anim); score_hold_func.call()
		return
	if str(holds[time].EXTRA) == "no_anim_note":
		score_hold_func.call()
		return
	if str(holds[time].EXTRA) == "hurt_note":
		score_hold_func.call()
		return
	if timeout: miss_hold_func.call()
	elif str(holds[time].EXTRA) == "0.0": _player_play_anim(player, tap_anim); score_hold_func.call()
