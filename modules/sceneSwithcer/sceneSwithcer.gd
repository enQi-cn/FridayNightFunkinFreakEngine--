extends CanvasLayer

var changing:bool = false
var last_scene:String = ProjectSettings.get_setting("application/run/main_scene")
var now_scene:String = ProjectSettings.get_setting("application/run/main_scene")


func change_scene(scene: String, reload:bool = false) -> void:
	if not reload:
		last_scene = now_scene
		now_scene = scene
	
	changing = true
	$AnimationPlayer.play("change_scene_start")
	await $AnimationPlayer.animation_finished
	
	get_tree().change_scene_to_file(scene)
	get_tree().paused = false
	$AnimationPlayer.play("change_scene_end")
	await $AnimationPlayer.animation_finished
	changing = false

func cut_back_scene() -> void:
	change_scene( last_scene )
