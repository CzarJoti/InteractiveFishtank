extends Node3D

var has_goal: bool = false
var goal_location: Vector3

@export var animations: AnimationPlayer

@export var camera: SceneCamera
@export var bounding_box: AABB
@export var goal_distance_buffer: float = 0.1

@export_group("Speed Scale")
@export var global_speed_scale: float = 1.2
@export var max_speed_scale: float = 2.0
@export var min_speed_scale: float = 0.6

@export_group("Horizontal Movement")
@export var horizontal_speed: float = 0.4
@export var horizontal_acceleration: float = 0.5
@export var horizontal_deceleration: float = 0.6
@export var move_angle_threshold: float = 12.0

@export_group("Vertical Movement")
@export var vertical_speed: float = 0.1
@export var vertical_acceleration: float = 0.15
@export var vertical_deceleration: float = 0.2

@export_group("Rotation")
## deg/second.
@export var rotation_speed: float = 40.0
## deg/second squared.
@export var rotation_acceleration: float = 80.0
## deg/second squared.
@export var rotation_deceleration: float = 100.0

@export_group("Goal Time Range")
@export var max_goal_time: float = 2.0
@export var min_goal_time: float = 1.0

var time_to_next_goal: float

var current_horizontal_speed: float = 0.0
var current_vertical_velocity: float = 0.0
# radians/sec
var current_angular_velocity: float = 0.0 

func set_next_goal_time() -> void:
	time_to_next_goal = randf_range(min_goal_time, max_goal_time)

func finish_goal() -> void:
	has_goal = false
	set_next_goal_time()

func set_next_goal_location() -> void:
	var x := randf_range(bounding_box.position.x, bounding_box.position.x + bounding_box.size.x)
	var y := randf_range(bounding_box.position.y, bounding_box.position.y + bounding_box.size.y)
	var z := randf_range(bounding_box.position.z, bounding_box.position.z + bounding_box.size.z)
	set_goal_location(Vector3(x, y, z))

func set_goal_location(v: Vector3) -> void:
	goal_location = v
	has_goal = true

func _ready() -> void:
	if camera:
		camera.mouse_click.connect(_on_mouse_click)
	set_next_goal_time()

func _process(delta: float) -> void:
	var desired_horiz_speed := 0.0
	var desired_vert_vel := 0.0
	var desired_ang_vel := 0.0
	var flat_goal := global_position
	var flat_dist := 0.0
	var angle_diff := 0.0
	var has_horizontal_target := false

	if has_goal:
		flat_goal = Vector3(goal_location.x, global_position.y, goal_location.z)
		var towards_vec := flat_goal - global_position
		flat_dist = towards_vec.length()

		if  !towards_vec.is_zero_approx():
			has_horizontal_target = true
			var target_yaw := atan2(-towards_vec.x, -towards_vec.z)
			angle_diff = angle_difference(global_rotation.y, target_yaw)
			var abs_angle := absf(angle_diff)

			var max_rot := deg_to_rad(rotation_speed)
			var rot_decel := deg_to_rad(rotation_deceleration)
			desired_ang_vel = signf(angle_diff) * _desired_velocity(max_rot, rot_decel, abs_angle)

			if abs_angle <= deg_to_rad(move_angle_threshold):
				desired_horiz_speed = _desired_velocity(horizontal_speed, horizontal_deceleration, flat_dist)

		var y_diff := goal_location.y - global_position.y
		var abs_y := absf(y_diff)
		if abs_y > 0.0001:
			var safe_vert_speed := _desired_velocity(vertical_speed, vertical_deceleration, abs_y)
			desired_vert_vel = signf(y_diff) * safe_vert_speed

		if global_position.distance_to(goal_location) <= goal_distance_buffer:
			finish_goal()
	else:
		time_to_next_goal -= delta
		if time_to_next_goal <= 0.0:
			set_next_goal_location()

	current_angular_velocity = _approach_velocity(
		current_angular_velocity,
		desired_ang_vel,
		deg_to_rad(rotation_acceleration),
		deg_to_rad(rotation_deceleration),
		delta
	)
	var rot_step := current_angular_velocity * delta
	if has_horizontal_target && signf(rot_step) == signf(angle_diff):
		rot_step = clampf(rot_step, -absf(angle_diff), absf(angle_diff))
	global_rotation.y = wrapf(global_rotation.y + rot_step, -PI, PI)

	current_horizontal_speed = _approach_velocity(
		current_horizontal_speed,
		desired_horiz_speed,
		horizontal_acceleration,
		horizontal_deceleration,
		delta
	)
	animations.speed_scale = remap(current_horizontal_speed, 0.0, horizontal_speed, min_speed_scale, max_speed_scale) * global_speed_scale
	if current_horizontal_speed > 0.0:
		if has_horizontal_target:
			global_position = global_position.move_toward(flat_goal, current_horizontal_speed * delta)
		else:
			var forward := -global_transform.basis.z
			forward.y = 0.0
			if  !forward.is_zero_approx():
				global_position += forward.normalized() * current_horizontal_speed * delta

	current_vertical_velocity = _approach_velocity(
		current_vertical_velocity,
		desired_vert_vel,
		vertical_acceleration,
		vertical_deceleration,
		delta
	)
	var vert_step := current_vertical_velocity * delta
	if has_goal:
		var remaining_y := goal_location.y - global_position.y
		if signf(vert_step) == signf(remaining_y):
			vert_step = clampf(vert_step, -absf(remaining_y), absf(remaining_y))
	global_position.y += vert_step

func _approach_velocity(current: float, target: float, accel: float, decel: float, delta: float) -> float:
	var speeding_up := absf(target) > absf(current) && (is_zero_approx(current) || signf(target) == signf(current))
	var rate := accel if speeding_up else decel
	return move_toward(current, target, rate * delta)

func _on_mouse_click(pos: Vector3) -> void:
	set_goal_location(pos)
	
func _desired_velocity(max_speed: float, deceleration: float, dist: float) -> float:
	return minf(max_speed, sqrt(2.0 * deceleration * dist))
