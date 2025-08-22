class_name FunkinSprite extends Node2D 

var _idle_able: bool = true
var anim_speed: float = 1.0
var playing_anim: String = "":
	set = change_anim
var character_state: String = ""
var cam_pos: Vector2 = Vector2.ZERO

@export var ANIM_SPEED: float = 1.0
@export var ANIM_LOOP: bool = false
@export var ANIM_LOOP_IDLE: bool = true
@export var CAM_OFFSET: Vector2 = Vector2.ZERO
@export var CAM_SMOOTH_OFFSET: bool = false
@export var CAM_SMOOTH_OFFSET_L: float = 15.0
@export var HEALTH_COLOR: Color = Color.WHITE
@export var ANIM_PLAYER: AnimationPlayer
@export var TWO_D_SPRITE: bool = true
@export var THR_D_SPRITE: bool = false


func _ready() -> void:
	anim_speed = ANIM_SPEED
	if TWO_D_SPRITE:
		ANIM_PLAYER.animation_finished.connect(_on_anim_finished)
		MusicController.each_two_beat.connect(_idle)


func _process(_delta: float) -> void:
	var abs_scale: Vector2 = get_parent().global_scale
	var offset_cam: Vector2 = Vector2.ZERO
	if CAM_SMOOTH_OFFSET:
		match playing_anim:
			"up":
				offset_cam.y -= CAM_SMOOTH_OFFSET_L * abs_scale.y
			"down":
				offset_cam.y += CAM_SMOOTH_OFFSET_L * abs_scale.y
			"left":
				offset_cam.x -= CAM_SMOOTH_OFFSET_L * abs_scale.x
			"right":
				offset_cam.x += CAM_SMOOTH_OFFSET_L * abs_scale.x
	cam_pos = (global_position + Vector2(CAM_OFFSET.x,CAM_OFFSET.y) * abs_scale) + offset_cam

func _idle(_beats: int = 0):
	if _idle_able:
		if ANIM_LOOP:
			_play_animation(_get_idle_name(), _get_idle_speed())
		else:
			_play_animation(_get_idle_name(), anim_speed)

func _play_animation(anim: String = "idle", speed: float = anim_speed):
	if TWO_D_SPRITE:
		if anim != _get_idle_name():
			_idle_able = false
		ANIM_PLAYER.speed_scale = speed
		ANIM_PLAYER.play(StringName(anim))
		ANIM_PLAYER.seek(0)
		ANIM_PLAYER.advance(0)

func _get_idle_speed() -> float:
	if TWO_D_SPRITE:
		return (ANIM_PLAYER.get_animation(_get_idle_name()).length / (MusicController.next_beat_target - MusicController.playing_pos))
	return 1.0

func _get_idle_name() -> StringName:
	return "idle" + character_state

func _on_anim_finished(anim_name: StringName):
	_idle_able = true
	if anim_name != ( _get_idle_name() ):
		_idle()

func change_anim(new_anim: String):
	playing_anim = new_anim
	_play_animation(new_anim + character_state)

func get_icon_color() -> Color:
	return HEALTH_COLOR
