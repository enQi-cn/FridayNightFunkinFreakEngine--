class_name SettingsRecord extends Resource

@export var note_color_inverted:bool = false
@export var low_qucik_enable:bool = false
@export var ghost_tapping_enable:bool = true
@export var note_splashes_enable:bool = true
@export var timer_countdown:bool = true
@export var scroll_style:int = ScrollStyle.UP
@export var hold_style:int = HoldScrollStyle.PE
@export var delay:float = -0.01667

@export var key_up:String = "w"
@export var key_down:String = "s"
@export var key_left:String = "a"
@export var key_right:String = "d"

enum ScrollStyle {
	UP,
	DOWN,
	CENTRE
}
enum HoldScrollStyle {
	PE,
	KE,
	FE
}
