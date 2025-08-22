class_name FormaterFactory extends RefCounted

class PeKeToFeOld:
	static func fetch_format_song_json(song_json: Dictionary) -> Dictionary:
		var format_song_json:Dictionary = {}
		var changeBpm:bool = false
		var bpm:float = song_json["song"]["bpm"]
		
		format_song_json.sections = []
		format_song_json.songName = song_json["song"]["song"]
		format_song_json.songBpm = song_json["song"]["bpm"]
		format_song_json.songSpeed = song_json["song"]["speed"]
		format_song_json.players = {}
		format_song_json.players.bf = song_json["song"]["player1"]
		format_song_json.players.dad = song_json["song"]["player2"]
		
		for perPage in song_json["song"]["notes"]:
			
			var oneSection:Dictionary = {
				"beats":4,
				"bpm":bpm,
				"changeBpm":false,
				"gfSection":false,
				"mustHitSection":false,
				"sectionEvents": [],
				"sectionNotes":[]
			}
			if perPage.has("sectionBeats"):        #匹配 节拍数
				oneSection["beats"] = perPage["sectionBeats"]
			
			if perPage.has("mustHitSection"):      #匹配 切换镜头
				oneSection["mustHitSection"] = perPage["mustHitSection"]
			
			if perPage.has("gfSection"):           #匹配 gf镜头
				oneSection["gfSection"] = perPage["gfSection"]
			
			if perPage.has("changeBPM"):           #匹配 改变bpm
				changeBpm = perPage["changeBPM"]
				if changeBpm:
					bpm = perPage["bpm"]
			
			if changeBpm:                    #匹配 上一页改变bpm下一页也改变bpm 直到下一次再改变bpm
				oneSection["changeBpm"] = changeBpm
				oneSection["bpm"] = bpm
			
			for perNote in perPage["sectionNotes"]:      #匹配 箭头
				#[type,truck,time,bpm,toneLength]
				var addNote:Array = [
					0,
					0,
					0,
					0,
					0
				]
				addNote[2] = (perNote[0] as float)/1000.0#时间
				addNote[4] = (perNote[2] as float)/1000.0#长音
				if ! oneSection["mustHitSection"]:
					addNote[1] = perNote[1]     #轨道
				elif perNote[1] >= 4: #0,1,2,3/,4,5,6,7
					addNote[1] = perNote[1] - 4    #轨道
				else:
					addNote[1] = perNote[1] + 4    #轨道
				addNote[1] += 1
				oneSection["sectionNotes"].append_array(addNote)
			format_song_json["sections"].append(oneSection)
		return format_song_json

class FeOldToFeNew:
	const FileExample: Dictionary = {
		"setting": {
			"event_tracks": [8],
			"players": {
				"bf": "bf",
				"dad": "dad"
			},
			"stage": "stage",
			"tracks": 9
		},
		"song": {
			"name": "IDK",
			"speed": 1.0,
			"bpm" : 100
		},
		"sections": {
			"pages": [],
			"notes": [],
		}
	}
	const NoteExample: Dictionary = {
		"TIME": 0.0,
		"TONE": 0.0,
		"POS": 1,
		"EXTRA": 0
	}
	const PageExample: Dictionary = {
		"BEATS": 4,
		"BPM": 160,
		"C_BPM": false,
		"GF_SEC": false,
		"H_SEC": false
	}
	
	static func fetch_json_from_freak(freak: Dictionary) -> Dictionary:
		var new_freak: Dictionary = FileExample.duplicate(true)
		new_freak.setting.players = freak.get("players", {})
		new_freak.setting.stage = freak.get("stage", "stage")
		new_freak.song.name = freak.get("songName", "")
		new_freak.song.speed = freak.get("songSpeed", 1.0)
		new_freak.song.bpm = freak.get("songBpm", 100)
		for section in freak.sections:
			var _notes: Array = section.sectionNotes
			var page: Dictionary = PageExample.duplicate(true)
			var notes: Array = []
			page.BEATS = section.beats
			page.BPM = section.bpm
			page.C_BPM = section.changeBpm
			page.GF_SEC = section.gfSection
			page.H_SEC = section.mustHitSection
			var note_index: int = 0
			while note_index < len(_notes):
				var note: Dictionary = NoteExample.duplicate(true)
				note.TIME = _notes[note_index+2]
				note.TONE = _notes[note_index+4]
				note.POS = _notes[note_index+1]
				note.EXTRA = _notes[note_index+3]
				notes.push_back(note)
				note_index += 5
			new_freak.sections.pages.push_back(page)
			new_freak.sections.notes.push_back(notes)
		return new_freak
