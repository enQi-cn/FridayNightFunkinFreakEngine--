class_name RatingAccuracy
extends Resource

signal combos(String)
var click_range: float = Game.click_range
@export var song: String = ""
@export var score: float = 0.0
@export var state: String = "IDK"
@export var acc: float = 0.0
@export var delay_acc: float = 0.0

@export var cnt_sick: int = 0
@export var cnt_good: int = 0
@export var cnt_bad: int = 0
@export var cnt_shit: int = 0
@export var cnt_combo: int = 0
@export var cnt_miss: int = 0:
	set = _cnt_miss_changed
@export var cnt_delay: float = 0.0
@export var cnt_max_combo: int = 0

var quality:PackedStringArray = [
	"SFC",
	"GFC",
	"FC",
	"Perfect",
	"Great",
	"Good",
	"Mid",
	"Low",
	"WTF",
]

enum Grade {
	Sick,
	Good,
	Bad,
	Shit
}

func _remark() -> void:
	acc = roundf((score/((cnt_combo + cnt_miss)* 350.0))*10000.0)/100.0
	delay_acc = roundf((cnt_delay/Game.click_range)/float(cnt_combo+cnt_miss)*10000.0)/100.0
	if cnt_miss == 0:
		if cnt_combo == cnt_sick:
			state = quality[0]
		elif cnt_combo == (cnt_sick + cnt_good):
			state = quality[1]
		else :
			state = quality[2]
	else :
		if acc >= 90:
			state = quality[3]
		elif acc >= 80 and acc < 90:
			state = quality[4]
		elif acc >= 70 and acc < 80:
			state = quality[5]
		elif acc >= 60 and acc < 70:
			state = quality[6]
		elif acc >= 40 and acc < 60:
			state = quality[7]
		elif acc >= 0 and acc < 40:
			state = quality[8]

func _cnt_miss_changed(_cnt_miss:int) -> void:
	cnt_miss = _cnt_miss
	cnt_max_combo = 0
	_remark()

func check_score(delay:float = 0.0 , add_score:bool = true) -> void:
	var click_dealy:float = clampf(abs(delay), 0.0, Game.click_range)
	cnt_delay += Game.click_range-click_dealy
	
	if delay > click_range:
		cnt_miss += 1
	elif add_score:
		cnt_combo += 1
		cnt_max_combo += 1
		if (click_dealy <= click_range*0.2):
			score += 350
			cnt_sick += 1
			combos.emit(Grade.Sick)
		elif (click_dealy > click_range*0.2 and click_dealy <= click_range*0.4):
			score += 200
			cnt_good += 1
			combos.emit(Grade.Good)
		elif (click_dealy > click_range*0.4 and click_dealy <= click_range*0.6):
			score += 100
			cnt_bad += 1
			combos.emit(Grade.Bad)
		elif (click_dealy > click_range*0.6 and click_dealy <= click_range):
			score += 50
			cnt_shit += 1
			combos.emit(Grade.Shit)
	_remark()
