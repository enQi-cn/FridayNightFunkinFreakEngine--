extends Node
# static class Assets
class_name Assets

const user_path:String = "user://"

const settings_gui:String = "res://assets/shared/data/settings.json"
const settings_path:String = "user://FreakEngineSettings.tres"
const settings_keyBind_path:String = "user://FreakEngineKeyBind.json"
const settings_keyBind_data_path:String = "FreakEngineKeyBindData.json"

const note_shader:String = "res://assets/shared/shaders/note.tres"

const song_inst_path:String = "res://assets/songs/{song}/Inst.ogg"
const song_voices_path:String = "res://assets/songs/{song}/Voices.ogg"
const song_data_path:String = "res://assets/songs/{song}/{song}.json"
const song_script_path:String = "res://scripts/songs/{song}.gd"
const song_list_path:String = "res://config_songs.cfg"

const stage_data_path:String = "res://assets/shared/data/stages/{stage}.tres"
const stage_texture_path:String = "res://assets/shared/images/stages/{texture}.png"

const icon_path:String = "res://assets/images/icons/icon-{name}.png"
const funkin_character_path:String = "res://assets/images/characters/{name}.tres"
const funkin_character_data_path:String = "res://assets/data/characters/{name}.tres"
const funkin_sprite_path:String = "res://modules/funkinSprite/funkinSprite.tscn"

const freeplay_path:String = "res://states/freeplay/freeplay.tscn"
const game_path:String = "res://states/playState/playState.tscn"
const chart_editor_path:String = "res://states/chartEditor/chartEditor.tscn"

const freeplay_font:String = "res://assets/font/FNF.fnt"
const editor_font:String = "res://assets/font/Bit Cell.ttf"

const mod_note:String = "res://modules/funkinNote/funkinNote.tscn"

static var note_frames: SpriteFrames = preload("res://assets/shared/images/notes/Note_assets.res")
static var character_frames: Dictionary = {}
static var character_loaded_func: Callable
const event_texture := preload("res://assets/shared/images/eventArrow.png")
const debug_font := preload("res://assets/font/VCR_OSD_MONO.ttf")

static func get_keyBind_dic() -> Dictionary:
	if FileAccess.file_exists(settings_keyBind_path):
		return Assets.get_json(settings_keyBind_path)
	else :
		return Assets.get_json("res://assets/shared/data/keybind.json")

static func get_data(sth_name:String):
	print("load: " + user_path + sth_name)
	var file = FileAccess.open(user_path + sth_name, FileAccess.READ)
	var getData = file.get_var()
	return getData

static func save_data(sth_name:String,sth_save) -> void:
	print("save: " + user_path + sth_name)
	var file = FileAccess.open(user_path + sth_name,FileAccess.WRITE)
	file.store_var(sth_save)

static func get_json(path:String) -> Variant:
	print("load: " + path)
	var file = FileAccess.open(path,FileAccess.READ)
	var jsonObj = JSON.new()
	jsonObj.parse(file.get_as_text())
	return jsonObj.get_data()

static func get_txt(path:String) -> String:
	print("load: " + path)
	var file = FileAccess.open(path,FileAccess.READ)
	var getTxt:String = file.get_as_text()
	return getTxt

static func save_json(path:String, savefile:Dictionary) -> void:
	print("save: " + path)
	var _file = FileAccess.open(path, FileAccess.WRITE)
	_file.store_string(JSON.stringify(savefile, "\t"))

static func get_icon(character_name:String = "face") -> CompressedTexture2D:
	var iconPath: String = icon_path.format({"name": character_name})
	if ResourceLoader.exists(iconPath):
		return load(iconPath)
	else :
		return preload("res://assets/images/icons/icon-face.png")

static func get_song(song_name:String) -> Dictionary:
	var songJson:Dictionary = get_json( song_data_path.format(
		{"song":song_name} ) )
	Game.song_json = songJson
	Game.song_speed = songJson.song.speed if Game.settings.scroll_style != SettingsRecord.ScrollStyle.DOWN else songJson.song.speed * -1
	Game.stored_notes = filter_note(songJson.sections.notes)
	Game.out_range = -252.0 / ( 400.0 * abs(Game.song_speed) ) 
	print("New song inited")
	return songJson

static func filter_note(notes: Array) -> Array:
	var filtered_notes: Array = []
	for pages in len(notes):
		filtered_notes.append([])
		for note in notes[pages]:
			if not Game.song_json.setting.get_or_add("event_tracks", []).has(note.POS-1):
				filtered_notes[pages].append(note)
	return filtered_notes

static func get_song_script(song_name:String):
	var songScript = load(
		song_script_path.format( {
			"song": song_name } ) )
	return songScript

static func get_song_audios(song_name:String) -> Array: #[inst , voices]
	var inst_path:String = song_inst_path.format( 
			{"song": song_name} )
	var voices_path:String = song_voices_path.format( 
			{"song": song_name} )
	var inst_stream = load(inst_path)
	var voices_stream = load(voices_path)
	var songAudios:Array = [inst_stream, voices_stream]
	return songAudios

static func get_song_list() -> Dictionary:
	var json:Dictionary = {"options": []}
	var songs:ConfigFile = ConfigFile.new()
	songs.load(song_list_path)
	for song in songs.get_sections():
		json.options.append( {"name": songs.get_value(song, "name", "UNNAMED"),
								"song": song, "icon": songs.get_value(song, "icon", "bf")})
	json.options.append_array([{"name": "OPTIONS", "openScene": "res://states/settings/settings.tscn"}])
	return json

static func get_stage(stage_name:String) -> FunkinStage:
	var stage: FunkinStage = ResourceLoader.load(stage_data_path.format({"stage": stage_name}))
	return stage

static func get_stage_texture(texture_name:String) -> CompressedTexture2D:
	var newTexture = load( stage_texture_path.format(
		{ "texture": texture_name } ) )
	return newTexture
