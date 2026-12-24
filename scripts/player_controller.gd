extends CharacterBody3D

@export var move_speed: float = 8.0
@export var sprint_speed: float = 13.0
@export var wall_run_speed: float = 11.5
@export var jump_velocity: float = 6.2
@export var wall_jump_up: float = 7.2
@export var wall_jump_push: float = 9.0
@export var gravity: float = 16.0
@export var wall_gravity: float = 3.2
@export var max_wall_run_time: float = 1.6
@export var wall_tilt_deg: float = 10.0
@export var tilt_speed: float = 10.0

@onready var camera: Camera3D = $Camera3D

var is_wall_running: bool = false
var wall_run_timer: float = 0.0
var wall_normal: Vector3 = Vector3.ZERO

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * 0.003)
		camera.rotate_x(-event.relative.y * 0.003)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else move_speed

	if is_on_floor():
		is_wall_running = false
		wall_run_timer = 0.0
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_velocity
	else:
		var can_wall_run := is_on_wall() and input_dir.y < 0.0 and wall_run_timer < max_wall_run_time
		if can_wall_run:
			if not is_wall_running:
				wall_normal = get_wall_normal()
				velocity.y = max(velocity.y * 0.35, 0.0)
			is_wall_running = true
			wall_run_timer += delta
			velocity.y -= wall_gravity * delta

			var wall_forward := -wall_normal.cross(Vector3.UP).normalized()
			if wall_forward.dot(-transform.basis.z) < 0.0:
				wall_forward = -wall_forward
			velocity.x = wall_forward.x * wall_run_speed
			velocity.z = wall_forward.z * wall_run_speed

			if Input.is_action_just_pressed("jump"):
				velocity = wall_normal * wall_jump_push + Vector3.UP * wall_jump_up
				is_wall_running = false
		else:
			is_wall_running = false
			velocity.y -= gravity * delta

	if not is_wall_running:
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)

	var side := wall_normal.dot(transform.basis.x)
	var target_tilt := 0.0
	if is_wall_running:
		target_tilt = deg_to_rad(wall_tilt_deg) if side >= 0.0 else deg_to_rad(-wall_tilt_deg)
	camera.rotation.z = lerp_angle(camera.rotation.z, target_tilt, tilt_speed * delta)

	move_and_slide()
