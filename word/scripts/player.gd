extends CharacterBody3D

## 移动参数
@export var walk_speed: float = 5.0
@export var sprint_speed: float = 10.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002
@export var acceleration: float = 12.0

## 重力
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

## 视角控制
@onready var camera: Camera3D = $Camera3D
var is_looking: bool = false
var yaw: float = 0.0
var pitch: float = 0.0

func _ready() -> void:
	# 初始化视角朝向
	yaw = rotation.y
	pitch = camera.rotation.x
	# 捕获鼠标模式 - 仅在右键按下时启用
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _input(event: InputEvent) -> void:
	# 按住鼠标右键开始/停止视角控制
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				is_looking = true
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			else:
				is_looking = false
				Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# 鼠标移动控制视角
	if event is InputEventMouseMotion and is_looking:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clampf(pitch, deg_to_rad(-89.0), deg_to_rad(89.0))

func _physics_process(delta: float) -> void:
	# 应用重力
	if not is_on_floor():
		velocity.y -= gravity * delta

	# 跳跃
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# 获取移动输入
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	
	# 根据摄像机朝向计算移动方向（注意 Y 轴取反，因为 Input.get_vector 中 Y 正方向为 down）
	var direction := Vector3.ZERO
	var forward := Vector3.FORWARD.rotated(Vector3.UP, yaw)
	var right := Vector3.RIGHT.rotated(Vector3.UP, yaw)
	direction = (forward * -input_dir.y + right * input_dir.x).normalized()

	# 应用速度（带加速和平滑过渡）
	var target_speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var target_velocity := direction * target_speed
	
	velocity.x = move_toward(velocity.x, target_velocity.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, acceleration * delta)

	move_and_slide()

	# 更新旋转
	rotation.y = yaw
	camera.rotation.x = pitch
