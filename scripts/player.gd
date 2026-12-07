extends CharacterBody3D

signal interaction_target_changed(available: bool)
signal log_inspected
signal restart_requested

const WALK_SPEED := 3.6
const SPRINT_SPEED := 6.0
const MOUSE_SENSITIVITY := 0.0022

@onready var camera: Camera3D = $Camera3D
@onready var interaction_ray: RayCast3D = $Camera3D/InteractionRay
var can_inspect := false
var inspection_complete := false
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
	if event.is_action_pressed("interact") and _sees_log() and not inspection_complete:
		inspection_complete = true
		log_inspected.emit()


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
	move_and_slide()

	var target_available := (
		Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not inspection_complete and _sees_log()
	)
	if can_inspect != target_available:
		can_inspect = target_available
		interaction_target_changed.emit(can_inspect)


func _sees_log() -> bool:
	interaction_ray.force_raycast_update()
	var target := interaction_ray.get_collider() as Area3D
	return target != null and target.is_in_group("arrival_log")


func reset_at(start: Vector3) -> void:
	position = start
	velocity = Vector3.ZERO
	rotation = Vector3(0, -0.12, 0)
	camera.rotation = Vector3(-0.025, 0, 0)
	reset_physics_interpolation()
