class_name FunkinStage
extends Resource

@export var stage: PackedScene
@export var character_list: Array[FunkinStageCharacter] = []
@export var CAM_LERP_SPEED: float = 0.04
@export var CAM_ZOOM: float = 1.0
var stage_instance

func setup_to_scene(parent_node: Node, players_dict: Dictionary = {}, name: StringName = &"stage") -> void:
	PlayState.cam_zoom_add = CAM_ZOOM - 1.0
	PlayState.cam_lerp_speed = CAM_LERP_SPEED
	var new_scene := stage.instantiate()
	new_scene.name = name
	parent_node.add_child(new_scene)
	stage_instance = new_scene
	for player_loc in players_dict:
		for index in character_list:
			if index.location == player_loc:
				Game.players[player_loc] = stage_instance.get_node(index.character)
