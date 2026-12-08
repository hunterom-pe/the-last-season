extends CharacterBody3D

signal walked(previous: Vector3, current: Vector3)
signal target_changed(target: StringName)
signal interacted(target: StringName)
signal restart_requested

const WALK_SPEED := 3.6
const SPRINT_SPEED := 6.0
const MOUSE_SENSITIVITY := 0.0022

@onready var camera: Camera3D = $Camera3D
@onready var interaction_ray: RayCast3D = $Camera3D/InteractionRay
var aimed_target: StringName
var accept_look_after := 0


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			# Ignore the mouse warp generated when macOS captures the pointer.
			accept_look_after = Time.get_ticks_msec() + 100
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if event is InputEventMouseMotion and Time.get_ticks_msec() >= accept_look_after:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera.rotation.x = clampf(
			camera.rotation.x - event.relative.y * MOUSE_SENSITIVITY, -1.47, 1.47
		)
	if event.is_action_pressed("restart"):
		restart_requested.emit()
	if event.is_action_pressed("interact"):
		interacted.emit(_target_under_cursor())


func _physics_process(delta: float) -> void:
	var movement := Vector2.ZERO
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		movement = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	var heading := transform.basis * Vector3(movement.x, 0.0, movement.y)
	var speed := SPRINT_SPEED if Input.is_action_pressed("sprint") else WALK_SPEED
	velocity.x = move_toward(velocity.x, heading.x * speed, 24.0 * delta)
	velocity.z = move_toward(velocity.z, heading.z * speed, 24.0 * delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	var previous := global_position
	move_and_slide()
	walked.emit(previous, global_position)

	var target: StringName
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		target = _target_under_cursor()
	if aimed_target != target:
		aimed_target = target
		target_changed.emit(target)


func _target_under_cursor() -> StringName:
	interaction_ray.force_raycast_update()
	var target := interaction_ray.get_collider() as Area3D
	return target.get_meta(&"lookout_target", &"") if target != null else &""


func reset_at(start: Vector3, heading: float) -> void:
	position = start
	velocity = Vector3.ZERO
	rotation = Vector3(0, heading, 0)
	camera.rotation = Vector3(-0.025, 0, 0)
	aimed_target = &""
	reset_physics_interpolation()
