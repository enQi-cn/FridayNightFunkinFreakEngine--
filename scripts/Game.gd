extends Node

signal health_changed()
signal continue_combo()
# health
var health: float = 50:
	set = _set_health
var health_scale: float = 1.0
var health_scale_tone: float = 0.5
# custom_data
var debug_mode: bool = false
var rating_acc: RatingAccuracy = RatingAccuracy.new()
var settings: SettingsRecord = SettingsRecord.new()
var players: Dictionary = {}
var stored_notes: Array = []
# song
const click_range:float = 0.24
var botplay: bool = false:
	set = _set_botplay
var song_json: Dictionary = {}
var song_speed: float = 1.0
var prepare_time: float = 0.0
var out_range: float = 1.0
var song_difficulty: String = "Normal"

func _ready() -> void:
	_setup()

func _setup() -> void:
	load_settings_data()
	load_keyBind_data()

func load_keyBind_data() -> void:
	var config_keys:PackedStringArray = ["key_left", "key_down", "key_up", "key_right"]
	for key in config_keys:
		var new_action:InputEventKey = InputEventKey.new()
		new_action.keycode = OS.find_keycode_from_string(settings.get(key))
		InputMap.action_erase_events(key)
		InputMap.action_add_event(key,new_action)

func load_settings_data() -> void:
	if FileAccess.file_exists(Assets.settings_path):
		settings = ResourceLoader.load(Assets.settings_path)

func save_settings_data() -> void:
	self.settings.delay = MusicController.delay
	ResourceSaver.save(self.settings, Assets.settings_path)
	print("settings saved")

func _set_health(new_value):
	health = clamp(new_value,0,100)
	emit_signal("health_changed")

func _set_botplay(bot_playing:bool):
	botplay = bot_playing

func take_symbol(number:float):
	return (number/abs(number))

func is_between(num_a:float,num_b:float,num_c:float):
	return ( num_a >= num_b and num_a <= num_c )
