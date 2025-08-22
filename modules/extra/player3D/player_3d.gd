extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
@export var camera_root: Node3D
var cam_smooth_step: float = 0.2
var mouse_sen: float = 0.1

var cam_rotation_lerp: Vector3 = Vector3.ZERO

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta: float) -> void:
	self.rotation.y = lerp_angle(self.rotation.y, cam_rotation_lerp.y, 1.0)
	camera_root.rotation.x = lerp_angle(camera_root.rotation.x, cam_rotation_lerp.x, cam_smooth_step)
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		
	move_and_slide()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		cam_rotation_lerp.y -= deg_to_rad(event.relative.x * mouse_sen)
		cam_rotation_lerp.x = clamp(cam_rotation_lerp.x - deg_to_rad(event.relative.y * mouse_sen),
																-PI* 0.5,
																PI* 0.5) 
