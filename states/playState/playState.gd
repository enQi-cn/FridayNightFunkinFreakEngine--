class_name PlayState extends Node2D

signal event_trigger(Dictionary)
signal start()
const time_text: String = "{minute}:{second}{botplay}"
const info_text: String = " Misses: {misses} | Combo: {combo} | Score: {score} | Accuracy: {delay_acc}~{acc}%[{state}]"
const pause_settings: Dictionary = {
	"options":[
	{
		"name":"RESUME",
		"event":"RESUME"
	},
	{
		"name":"RESTART SONG",
		"event":"RESTARTSONG"
	},
	{
		"name":"BOTPLAY",
		"event":"BOTPLAY"
	},
	{
		"name":"EXIT TO MENU",
		"event":"EXITTOMENU"
	} , ] }
const normal_camera_size: Vector2 = Vector2(1280,720)
static var instance: PlayState

# Values about health
@onready var health_bar: TextureProgressBar = $"Hub/Content2D/HealthBar"
@onready var health_bar_info: Label = $"Hub/Content2D/Info"
var using_happy_icon: bool = false
var health_bar_real: float = 50

# Values about cam
@export var cam: Camera2D
static var using_cam_beat:bool = true
static var using_cam_pos: bool = true
static var cam_zoom_add: float = 0
static var cam_zoom: float = 1.0
static var cam_lerp_speed: float = 0.04
static var cam_beat_strength: float = 1.025

# Values about icon
@export var bf_icon: Sprite2D
@export var dad_icon: Sprite2D
static var using_icon_zoom: bool = true
static var icon_zoom: float = 1.0
static var icon_beat_strength: float = 1.2

# Values about ui
@export var ui_start: TextureButton
static var ui_rot: float = 0.0
static var ui_zoom_scale: float = 1

# Values ...
@export var timer: Label
@export var timer_progress_bar: TextureProgressBar
@export var prepare_timer: Timer
@export var setting: FunkinMenu
@export var note_tracks: Array[FunkinNote]
var _cnt_prepare: int = 0
var event_timers: Array[SceneTreeTimer] = []


func _ready():
	PlayState.instance = self
	MusicController.stop_playing()
	MusicController.start_new_song(MusicController.playing_song , true)
	MusicController.finished.connect(SceneSwitcher.cut_back_scene)
	Game.rating_acc = RatingAccuracy.new()
	setting.close_list.connect(self._list_closed)
	prepare_timer.timeout.connect(_count_prepare)
	if Game.settings.note_color_inverted:
		var shader:ShaderMaterial = ResourceLoader.load(Assets.note_shader)
		for note in note_tracks:
			note.set("material", shader)
	Game.health_changed.connect(self._set_health)
	Game.health = 50.0
	MusicController.each_four_beat.connect(self._each_page)
	MusicController.each_beat.connect(self._each_beat)
	MusicController.playing_pos -= MusicController.bpm_beats_length(Game.song_json.song.bpm, 4)
	ui_start.button_up.connect(self._start)
	note_tracks[4].note_clicked.connect(self.play_splashes.bind($"Hub/Content2D/Splashes5", ["left_0","left_1"]))
	note_tracks[5].note_clicked.connect(self.play_splashes.bind($"Hub/Content2D/Splashes6", ["down_0","down_1"]))
	note_tracks[6].note_clicked.connect(self.play_splashes.bind($"Hub/Content2D/Splashes7", ["up_0","up_1"]))
	note_tracks[7].note_clicked.connect(self.play_splashes.bind($"Hub/Content2D/Splashes8", ["right_0","right_1"]))
	#note_tracks[4].hold_ended.connect(self.play_splashes.bind($"Hub/Content2D/Splashes5", ["left_0","left_1"]))
	#note_tracks[5].hold_ended.connect(self.play_splashes.bind($"Hub/Content2D/Splashes6", ["down_0","down_1"]))
	#note_tracks[6].hold_ended.connect(self.play_splashes.bind($"Hub/Content2D/Splashes7", ["up_0","up_1"]))
	#note_tracks[7].hold_ended.connect(self.play_splashes.bind($"Hub/Content2D/Splashes8", ["right_0","right_1"]))
	if Game.song_json.setting.has("stage"):
		_load_scene(Game.song_json.setting.stage)
	for _page in 3:
		_read_notes(_page)
	_set_ui()


func _exit_tree() -> void:
	Game.players.clear()
	MusicController.finished.disconnect(SceneSwitcher.cut_back_scene)


func _start() -> void:
	var one_beat:float = MusicController.bpm_beats_length(Game.song_json.song.bpm, 1)
	_cnt_prepare = 0
	prepare_timer.wait_time = one_beat
	prepare_timer.start()
	get_tree().create_tween().tween_property(MusicController, "playing_pos", 0.0, one_beat*4)
	$"Hub/ContentUi/Start".hide()


func _count_prepare() -> void:
	_cnt_prepare += 1
	get_node("Intro" + str(_cnt_prepare)).play()
	if _cnt_prepare == 4:
		prepare_timer.stop()
		start.emit()
		MusicController.play_from_pos(0.0)
		$"Hub/ContentUi/Timer".show()


func _physics_process( delta: float) -> void:
	update_info()
	set_zoom(lerp(cam_zoom ,1.0 ,delta*4))
	set_icon_zoom(lerp(icon_zoom ,1.0 ,0.18))
	health_bar_info.set_scale(health_bar_info.scale.lerp(Vector2.ONE, delta * 4))
	$"Hub/ContentUi/Start".scale = Vector2.ONE * (round((1.0 + abs(sin(Time.get_ticks_msec() / 1000.0))*0.25)*100.0)/100.0 )
	if Game.debug_mode:
		cam.global_position = get_viewport().get_mouse_position()
	else :
		_match_cam()


func _match_cam() -> void:
	if using_cam_pos:
		if MusicController.hit_section:
			if Game.players.has("bf"):
				cam.global_position = cam.global_position.lerp(Game.players.bf.cam_pos, cam_lerp_speed)
		else :
			if Game.players.has("dad"):
				cam.global_position = cam.global_position.lerp(Game.players.dad.cam_pos, cam_lerp_speed)
		if MusicController.gf_section and Game.players.has("gf"): 
			cam.global_position = cam.global_position.lerp(Game.players.gf.cam_pos, cam_lerp_speed)


func _load_scene(stage_name: String) -> void:
	var stage: FunkinStage = Assets.get_stage(stage_name)
	stage.setup_to_scene(self, Game.song_json.setting.players)
	
	#if Game.players.has("dad"):
	#	change_icon(0, Game.players.dad.name, Game.players.dad.data.healthColor)
	#if Game.players.has("bf"):
	#	change_icon(1, Game.players.bf.name, Game.players.bf.data.healthColor)
	#	using_happy_icon = bf_icon.texture.get_width() > 300.0


func _set_ui() -> void:
	var get_splashe: Callable = func(num:int): return(get_node("Hub/Content2D/Splashes"+str(num+5)))
	if !Game.settings.note_splashes_enable:
		for splashe in 4: get_splashe.call(splashe).hide()
	match Game.settings.scroll_style:
		SettingsRecord.ScrollStyle.UP:
			pass
		SettingsRecord.ScrollStyle.DOWN:
			timer.position.y = 639.5
			for note in note_tracks: note.position.y = 720 - note.position.y
			for splashe in 4: get_splashe.call(splashe).position.y = 720 - get_splashe.call(splashe).position.y
			health_bar.position.y = 720 - health_bar.position.y
			health_bar_info.position.y = 112.0
		SettingsRecord.ScrollStyle.CENTRE:
			timer.position = Vector2.ONE * 8
			for splashe in 4: get_splashe.call(splashe).position.x -= 315.5
			for note in note_tracks:
				if note.bot_note:
					if note.track <= 2:
						note.position.x += 55.5
					elif (note.track >= 2 and note.track <= 4):
						note.position.x += 589.5
					note.modulate.a = 0.50
				else :
					note.position.x -= 315.5
	ui_start.position.y += 200
	ui_start.modulate = Color.TRANSPARENT
	var tweener := get_tree().create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK)
	tweener.tween_property(ui_start, "position:y", ui_start.position.y-200, 2.0)
	tweener.tween_property(ui_start, "modulate", Color.WHITE, 2.0)


func _read_notes(page: int = 0) -> void:
	_read_notes_core(page)


func _read_notes_core(page: int) -> void:
	if page < Game.stored_notes.size():
		for note in Game.stored_notes[page]:
			var POS: int = note.POS
			var TIME: float = note.TIME
			var EXTRA = note.EXTRA
			var TONE: float = note.TONE
			if POS <= len(note_tracks):
				note_tracks[POS-1].call_deferred(&"add_note",TIME, TONE, EXTRA)


func _read_events() -> void:
	for page in Game.song_json.sections:
		var event:int = 0
		while event != page.sectionEvents.size():
			var event_time:float = page.sectionEvents[event]
			var event_info = page.sectionEvents[event+1]
			var caller := func():event_trigger.emit(event_info)
			var _event_timer:SceneTreeTimer = get_tree().create_timer(event_time, false, false, false)
			_event_timer.timeout.connect( caller )
			event_timers.append( _event_timer )
			event += 2
			print("event : " + str(event_time))


func _set_health():
	health_bar_real = Game.health
	if Game.health > 80.0:
		if using_happy_icon:
			bf_icon.region_rect.position.x = 300.0
		else :
			bf_icon.region_rect.position.x = 0.0
		dad_icon.region_rect.position.x = 150.0
	elif Game.health < 20.0:
		bf_icon.region_rect.position.x = 150.0
		if using_happy_icon:
			dad_icon.region_rect.position.x = 300.0
		else :
			dad_icon.region_rect.position.x = 0.0
	elif (Game.health <= 80.0 and Game.health >= 20.0):
		bf_icon.region_rect.position.x = 0.0
		dad_icon.region_rect.position.x = 0.0


func _each_page(_beats: int):
	if using_cam_beat:
		cam_zoom += cam_beat_strength - 1.0
	_read_notes(MusicController.page + 2)


func _each_beat(_beats: int):
	if using_icon_zoom:
		set_icon_zoom(icon_beat_strength)


func _list_closed():
	set_process_input(true)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("key_enter"):
		setting.create_list(pause_settings)
		set_process_input(false)
	if event.is_action_pressed("key_debug"):
		SceneSwitcher.change_scene(Assets.chart_editor_path)


func add_main_note(pos:Vector2 = Vector2(0,0), bot_note:bool = true, note_owner:String = "bf", note_skin:String = "left", tap_key:String = "key_none"):
	var _main_note:FunkinNote = preload(Assets.mod_note).instantiate()
	_main_note.position = pos
	_main_note.scale = Vector2.ONE * 0.71
	_main_note.bot_note = bot_note
	_main_note.player = note_owner
	_main_note.note_skin_name = note_skin
	_main_note.tap_key = tap_key
	note_tracks.append( _main_note )
	$"Hub/Content2D".add_child( _main_note )


func change_icon(location: int, new_player: String ,new_color: Color) -> void: # 0 -> dad , 1 -> bf
	if location == 0:
		dad_icon.texture = Assets.get_icon(new_player)
		health_bar.tint_under = new_color
	elif location == 1:
		bf_icon.texture = Assets.get_icon(new_player)
		health_bar.tint_progress = new_color


func set_splashes_pos() -> void:
	$Hub/Content2D/Splashes5.position = note_tracks[4].position
	$Hub/Content2D/Splashes6.position = note_tracks[5].position
	$Hub/Content2D/Splashes7.position = note_tracks[6].position
	$Hub/Content2D/Splashes8.position = note_tracks[7].position


func play_splashes(_useless_info , node:AnimatedSprite2D, anims:Array ) -> void:
	node.scale = Vector2.ONE
	if str(_useless_info) as StringName == &"hold_splashes":
		var tweener := get_tree().create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tweener.tween_property(node, "scale", Vector2(0.7, 0.7), 0.3)
	node.set_frame_and_progress( 0, 0.0 ); node.play( anims.pick_random() )
	health_bar_info.set_scale(Vector2.ONE * 1.1)


func set_zoom(_zoom:float = 1.0):
	cam_zoom = _zoom
	var content_zoom_pos: Vector2 = ((normal_camera_size * cam_zoom * ui_zoom_scale)-normal_camera_size)*-0.5
	var content_rot_pos: Vector2 = (content_zoom_pos-normal_camera_size*0.5).rotated(deg_to_rad(ui_rot)) + normal_camera_size*0.5
	cam.set_zoom(Vector2.ONE * (cam_zoom_add+1-(1-cam_zoom)*0.5))
	$"Hub/Content2D".set_position( content_rot_pos )
	$"Hub/Content2D".set_rotation( deg_to_rad(ui_rot) )
	$"Hub/Content2D".set_scale( Vector2 (cam_zoom * ui_zoom_scale , cam_zoom * ui_zoom_scale ) )


func set_icon_zoom(new_zoom:float = 1.0):
	icon_zoom = new_zoom
	dad_icon.offset.x = -55 - 10 * ( new_zoom - 1) ; bf_icon.offset.x = 55 + 10 * ( new_zoom - 1)
	dad_icon.set_scale( Vector2(new_zoom,new_zoom) ); bf_icon.set_scale( Vector2(new_zoom,new_zoom) )


func update_info() -> void:
	health_bar.value = lerpf(health_bar.value, health_bar_real, 0.16)
	var progress:float = (100.0 - health_bar.value) / 100.0
	var icon_position = progress * health_bar.size.x
	dad_icon.position.x = icon_position
	bf_icon.position.x = icon_position
	health_bar_info.text = info_text.format( {
		"misses": Game.rating_acc.cnt_miss,
		"combo": Game.rating_acc.cnt_combo,
		"score": Game.rating_acc.score,
		"acc": Game.rating_acc.acc,
		"delay_acc": Game.rating_acc.delay_acc,
		"state": Game.rating_acc.state,
		"health": round(health_bar.value, ) 
		} )
	var count_time:float = (MusicController.song_length - MusicController.playing_pos) if Game.settings.timer_countdown else MusicController.playing_pos 
	var count_fmod:float = fmod(count_time, 60.0) 
	var second:String = str( floor(count_fmod) if Game.settings.timer_countdown else ceil(count_fmod) )
	var minute:String = str( floor( count_time/ 60.0 ) )
	second = second.left(len(second)-2)
	minute = minute.left(len(minute)-2)
	if len(minute) < 2: minute = "0" + minute; if len(second) < 2: second = "0" + second
	timer.text = time_text.format( { "minute": minute, "second": second, "botplay":(" BOT" if Game.botplay else "") } )
	timer_progress_bar.value = (MusicController.playing_pos/MusicController.song_length)*100.0
