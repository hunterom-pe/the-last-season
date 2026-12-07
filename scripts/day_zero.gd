extends Node3D

const TRAILHEAD := Vector2(-4.4, 35.0)
const CAB_START := Vector3(0.35, 8.22, -9.50)
const DAY_ONE_SCENE := "res://scenes/day_one.tscn"
const Ridge = preload("res://scripts/ridge.gd")
const LookoutShift = preload("res://scripts/lookout_shift.gd")

@export_range(0, 1) var day := 0

@onready var player = $Player
@onready var hud = $ArrivalHUD
@onready var sky = $Sunset

@onready var lookout = $Lookout

var shift: LookoutShift
var visited_evening_deck := false


func _ready() -> void:
	shift = LookoutShift.new(day)
	player.restart_requested.connect(_restart)
	player.target_changed.connect(_show_target)
	player.interacted.connect(_interact)
	hud.set_day(day)
	_restart()


func _unhandled_input(event: InputEvent) -> void:
	if day == 0 and shift.is_complete() and event.is_action_pressed("next_day"):
		get_tree().change_scene_to_file(DAY_ONE_SCENE)


func _physics_process(_delta: float) -> void:
	if player.position.y < -18.0 or Vector2(player.position.x, player.position.z).length() > 85.0:
		_reset_position()


func _reset_position() -> void:
	if day == 1:
		player.reset_at(CAB_START, PI)
		return
	var height := Ridge.height_at(TRAILHEAD.x, TRAILHEAD.y)
	player.reset_at(Vector3(TRAILHEAD.x, height + 0.12, TRAILHEAD.y), -0.12)


func _restart() -> void:
	set_process(false)
	visited_evening_deck = false
	lookout.extra_mug.hide()
	shift.restart()
	sky.set_opening_light(day)
	_reset_position()
	hud.set_step(shift.current())
	_show_target(&"")


func _show_target(target: StringName) -> void:
	hud.show_interaction(shift.current()["action"] if shift.matches(target) else "")


func _interact(target: StringName) -> void:
	if not shift.advance(target):
		return
	hud.set_step(shift.current())
	_show_target(target)
	if day == 1 and shift.is_complete():
		sky.settle_into_dusk()
		set_process(true)


func _process(_delta: float) -> void:
	if not visited_evening_deck:
		if not lookout.on_front_deck(player.global_position):
			return
		visited_evening_deck = true
		hud.set_step({"objective": "Off duty for the evening."})
	if lookout.desk_out_of_view(player.camera):
		lookout.extra_mug.show()
		set_process(false)
