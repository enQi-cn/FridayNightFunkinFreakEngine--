class_name FunkinRating
extends Node2D

const drop_speed:float = 2.225
var real_delta:float = 0
var life_time:float = 1
var rating_obj:Dictionary = {
	"x":0 , "y": 0 , "yspeed" : -2.0 , "texture" : null , "livingtime": 0 , "lifetime": 0}
var rating_images:Dictionary = {
	RatingAccuracy.Grade.Sick: preload("res://assets/shared/images/rating/sick.png"),
	RatingAccuracy.Grade.Good: preload("res://assets/shared/images/rating/good.png"),
	RatingAccuracy.Grade.Bad: preload("res://assets/shared/images/rating/bad.png"),
	RatingAccuracy.Grade.Shit: preload("res://assets/shared/images/rating/shit.png"),
	"0": preload("res://assets/shared/images/rating/num0.png"),
	"1": preload("res://assets/shared/images/rating/num1.png"),
	"2": preload("res://assets/shared/images/rating/num2.png"),
	"3": preload("res://assets/shared/images/rating/num3.png"),
	"4": preload("res://assets/shared/images/rating/num4.png"),
	"5": preload("res://assets/shared/images/rating/num5.png"),
	"6": preload("res://assets/shared/images/rating/num6.png"),
	"7": preload("res://assets/shared/images/rating/num7.png"),
	"8": preload("res://assets/shared/images/rating/num8.png"),
	"9": preload("res://assets/shared/images/rating/num9.png"),}
var _items:Array = []

func _ready():
	Game.rating_acc.combos.connect(self.add_rating)
	visibility_layer = 10

func _process(delta: float):
	real_delta = delta; queue_redraw()

func _draw():
	var item:int = 0
	while item != _items.size():
		_items[item].yspeed += real_delta * drop_speed
		_items[item].y += _items[item].yspeed
		_items[item].livingtime += real_delta
		
		if ["0","1","2","3","4","5","6","7","8","9"].has(_items[item].texture):
			draw_set_transform(Vector2(
				_items[item].x,
				_items[item].y ) ,
				0, Vector2(0.7 ,0.7) )
		else :
			draw_set_transform(Vector2(
				_items[item].x,
				_items[item].y ) )
		draw_texture(rating_images[_items[item].texture],
			Vector2.ZERO,
			Color(1,1,1,1.0 - ( _items[item].livingtime * 2/_items[item].lifetime ) ) )
		
		if _items[item].livingtime >= life_time:
			_items.remove_at(item)
		else :
			item += 1

func add_rating(grade: RatingAccuracy.Grade):
	var charx_x:float = 175
	var new_info:Dictionary = rating_obj.duplicate()
	new_info.texture = grade
	new_info.yspeed = randf_range(-0.5,-1); new_info.lifetime = randf_range(0.9,1.5)
	_items.append(new_info)
	for charx in str(Game.rating_acc.cnt_max_combo):
		var charx_info:Dictionary = rating_obj.duplicate()
		charx_info.x = charx_x; charx_info.y = 155;
		charx_info.texture = charx
		charx_info.yspeed = randf_range(-0.5,-1); charx_info.lifetime = randf_range(0.6,1.2)
		_items.append(charx_info)
		charx_x += 65.8
