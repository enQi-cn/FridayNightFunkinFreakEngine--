extends Node
class_name FunkinEvent

signal event_triggered()
var stored_events: Array = []
var running_events: Array = []

func _init() -> void:
	for note_group in Game.song_json.sections.notes:
		var new_events: Array = []
		for note in (note_group as Array):
			if Game.song_json.setting.get("event_tracks", []).has(note.POS-1.0):
				new_events.append(note)
		stored_events.append(new_events)
	MusicController.each_four_beat.connect(_each_page)
	running_events.append_array(stored_events[0])

func _process(_delta: float) -> void:
	var event_id: int = 0
	while event_id < len(running_events):
		var event_passed: bool = false
		if MusicController.playing_pos >= running_events[event_id].TIME:
			event_triggered.emit(running_events[event_id].EXTRA)
			running_events.remove_at(event_id)
			event_passed = true
		if not event_passed:
			event_id += 1

func _each_page(_beats: int) -> void:
	running_events.append_array(stored_events[MusicController.page])
