extends CanvasLayer
## 全局类 控制音量的类
var volume:float = 1.0
var show_progress:float = 0
var tweener:Tween

func _process( _delta: float ) -> void:
	var stretch:Vector2 = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height") ) / Vector2(get_viewport().size)
	var stretch_scale:float = stretch.x if stretch.x > stretch.y else stretch.y
	
	$"VolumeControl".scale = Vector2(stretch_scale,stretch_scale)
	$"VolumeControl".position.y = (-58.0 + 58*show_progress)*stretch_scale
	$"Label".text = "fps:{fps}, memory: {memory}MB".format(
		{"fps":Engine.get_frames_per_second(), "memory": round(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/(1024.0 * 1024.0)) } )
	$"Label".position = Vector2.ONE * 8 * stretch_scale
	$"Label".set("theme_override_font_sizes/font_size",int(16 * stretch_scale))

func _unhandled_input( event: InputEvent ) -> void:
	if event is InputEventKey:
		if event.is_action_pressed("key_plus"):
			volume += 0.1; show_volume()
		elif event.is_action_pressed("key_minus"):
			volume -= 0.1; show_volume()

func show_volume():
	volume = clamp( volume, 0.0, 1 )
	AudioServer.set_bus_volume_db(0,linear_to_db(volume))
	$VolumeControl/VolumeProgress.value = volume* 100.0
	show_progress = 1.0
	
	if tweener != null:
		tweener.kill()
	tweener = get_tree().create_tween().set_pause_mode( Tween.TWEEN_PAUSE_PROCESS )
	tweener.tween_property(self,"show_progress",0.0,0.25).set_delay( 1.0 )
