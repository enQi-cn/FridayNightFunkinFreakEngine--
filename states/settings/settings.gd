extends Node2D

var editing_key:StringName = ""
var changing_keys:bool = false
var editing_delay:bool = false

func _ready() -> void:
	set_process_unhandled_input(false)
	$"Settings".open_list.connect(_connection)
	$"Settings".create_list(Assets.get_json(Assets.settings_gui))
	$"Settings".open_selection.connect(_override_open_selection)

func _connection() -> void:
	for init_connect in $"Settings".show_list.options:
		if init_connect.has("connect"):
			var content = Game.settings.get(init_connect.connect[1])
			init_connect[init_connect.connect[0]] = "  " + str(content).to_upper()
			if init_connect.connect[1] == "scroll_style":
				init_connect[init_connect.connect[0]] = "  " + str(SettingsRecord.ScrollStyle.keys()[content]).to_upper()
			elif init_connect.connect[1] == "hold_style":
				init_connect[init_connect.connect[0]] = "  " + str(SettingsRecord.HoldScrollStyle.keys()[content]).to_upper()
			elif init_connect.connect[1] == "delay":
				init_connect[init_connect.connect[0]] = "  %ss" % [MusicController.delay]
			elif init_connect.connect[1] == "note_splashes_enable":
				init_connect[init_connect.connect[0]] = "  " + ("ENABLE" if Game.settings.note_splashes_enable else "DISABLE")

func _process(_delta: float) -> void:
	editing_key = "key_%s" % ($"Settings".show_list.options[$"Settings".choosed_option].name.to_lower())
	if editing_delay:
		$"Settings".show_list.options[$"Settings".choosed_option].suffix = "  %ss" % [MusicController.delay]
		if Input.is_action_just_pressed("key_left") || Input.is_action_just_pressed("key_right") :
			MusicController.delay += float(Input.get_action_strength("key_left") - Input.get_action_strength("key_right")) * 0.001
		if Input.is_action_just_pressed("key_enter"):
			editing_delay = false
			$"Delay".visible = editing_delay
			$"Settings".set_process_input(true)
			Game.save_settings_data()

func _override_open_selection(selection:Dictionary) -> void:
	if selection.has("openScene"):
		SceneSwitcher.change_scene(selection.openScene)
	if selection.has("openList"):
		$"Settings".destory_list()
		$"Settings".create_list(Assets.get_json(selection.openList))
	if selection.has("disableInput"):
		$"Settings".set_process_input(!selection.disableInput)
	if selection.has("lambda"):
		self.call(selection.lambda)

func settings_change_keyBind() -> void:
	$"Settings".destory_list()
	$"Settings".create_list(Assets.get_keyBind_dic())

func set_key() -> void:
	$"KeyBind".show()
	await get_tree().create_timer(0.5).timeout
	set_process_unhandled_input(true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		$"Settings".show_list.options[$"Settings".choosed_option].suffix = "  " + OS.get_keycode_string(event.keycode).to_upper()
		
		Game.settings.set(editing_key, OS.get_keycode_string(event.keycode))
		Game.save_settings_data()
		Assets.save_json(Assets.settings_keyBind_path,$"Settings".show_list)
		$"KeyBind".hide()
		set_process_unhandled_input(false)
		$"Settings".set_process_input(true)
		InputMap.action_erase_events(editing_key)
		InputMap.action_add_event(editing_key,event)

## 其他设置的绑定
func settings_open_folder() -> void:
	OS.shell_open(ProjectSettings.globalize_path(Assets.user_path))

func settings_change_scrollStyle() -> void:
	Game.settings.scroll_style = wrapi(Game.settings.scroll_style+1,0,3)
	$"Settings".show_list.options[$"Settings".choosed_option].suffix = "  " + SettingsRecord.ScrollStyle.keys()[Game.settings.scroll_style]
	Game.save_settings_data()

func settings_change_holdStyle() -> void:
	Game.settings.hold_style = wrapi(Game.settings.hold_style+1,0,3)
	$"Settings".show_list.options[$"Settings".choosed_option].suffix = "  " + SettingsRecord.HoldScrollStyle.keys()[Game.settings.hold_style]
	Game.save_settings_data()

func settings_change_delay() -> void:
	$"Delay".visible = true
	$"Settings".set_process_input(false)
	await get_tree().create_timer(0.1).timeout
	editing_delay = true

func settings_use_noteSplashes() -> void:
	Game.settings.note_splashes_enable = !Game.settings.note_splashes_enable
	$"Settings".show_list.options[$"Settings".choosed_option].suffix =  "  " + ("ENABLE" if Game.settings.note_splashes_enable else "DISABLE")
	Game.save_settings_data()

func settings_fullscreen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
