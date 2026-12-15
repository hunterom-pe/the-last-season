extends Node3D

const TRAILHEAD := Vector2(-4.4, 35.0)
const CAB_START := Vector3(0.35, 8.22, -9.50)
const DAY_ONE_SCENE := "res://scenes/day_one.tscn"
const DAY_TWO_SCENE := "res://scenes/day_two.tscn"
const TRAIL_SCENE := "res://scenes/trail_round.tscn"
const NIGHT_SCENE := "res://scenes/night_watch.tscn"
const DAWN_SCENE := "res://scenes/dawn.tscn"
const Ridge = preload("res://scripts/ridge.gd")
const LookoutShift = preload("res://scripts/lookout_shift.gd")

@export_enum("Day Zero", "Day One", "Day Two", "Day Two afternoon", "First night watch", "Day Three dawn") var day := 0

@onready var player = $Player
@onready var hud = $ArrivalHUD
@onready var sky = $Sunset

@onready var lookout = $Lookout

var shift: LookoutShift
var visited_evening_deck := false
var basin_chart_active := false


func _ready() -> void:
	shift = LookoutShift.new(day)
	player.restart_requested.connect(_restart)
	player.target_changed.connect(_show_target)
	player.interacted.connect(_interact)
	if day == 3:
		$TrailFork.loop_crossed.connect(_on_trail_crossed)
	hud.set_day(day)
	_restart()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("next_day"):
		return
	if day == 0 and shift.is_complete():
		get_tree().change_scene_to_file(DAY_ONE_SCENE)
	elif day == 1 and lookout.extra_mug.visible:
		get_tree().change_scene_to_file(DAY_TWO_SCENE)
	elif day == 2 and shift.is_complete():
		get_tree().change_scene_to_file(TRAIL_SCENE)
	elif day == 3 and shift.is_complete():
		get_tree().change_scene_to_file(NIGHT_SCENE)
	elif day == 4 and shift.is_complete():
		get_tree().change_scene_to_file(DAWN_SCENE)


func _physics_process(_delta: float) -> void:
	if player.position.y < -18.0 or Vector2(player.position.x, player.position.z).length() > 85.0:
		_reset_position()


func _reset_position() -> void:
	if day > 0:
		player.reset_at(CAB_START, PI)
		return
	var height := Ridge.height_at(TRAILHEAD.x, TRAILHEAD.y)
	player.reset_at(Vector3(TRAILHEAD.x, height + 0.12, TRAILHEAD.y), -0.12)


func _restart() -> void:
	set_process(false)
	visited_evening_deck = false
	lookout.extra_mug.visible = day >= 2
	basin_chart_active = day >= 3
	lookout.set_basin_chart(basin_chart_active)
	if day == 3:
		$TrailFork.active = false
	shift.restart()
	sky.set_opening_light(day)
	_reset_position()
	hud.set_step(shift.current())
	_show_target(&"")


func _show_target(target: StringName) -> void:
	hud.show_interaction(shift.current()["action"] if _can_use(target) else "")


func _can_use(target: StringName) -> bool:
	return shift.matches(target) and (day != 2 or target != &"map" or basin_chart_active)


func _interact(target: StringName) -> void:
	if not _can_use(target):
		return
	shift.advance(target)
	hud.set_step(shift.current())
	_show_target(target)
	if day == 4 and target == &"radio":
		sky.begin_watch()
	elif day == 3:
		$TrailFork.active = not shift.is_complete()
	elif day == 1 and shift.is_complete():
		sky.settle_into_dusk()
		set_process(true)
	elif day == 2 and target == &"radio" and shift.matches(&"survey"):
		set_process(true)


func _process(_delta: float) -> void:
	if day == 2:
		if lookout.out_of_view(player.camera, lookout.map_frame, 0.025):
			lookout.set_basin_chart(true)
			basin_chart_active = true
			set_process(false)
		return
	if not visited_evening_deck:
		if not lookout.on_front_deck(player.global_position):
			return
		visited_evening_deck = true
		hud.set_step({"objective": "Off duty for the evening."})
	if lookout.out_of_view(player.camera, lookout.desk_top, 0.20):
		lookout.extra_mug.show()
		hud.set_step({"objective": "Off duty for the evening.", "next": "N   Begin Day Two"})
		set_process(false)


func _on_trail_crossed() -> void:
	if shift.advance(&"walk_draw"):
		hud.set_step(shift.current())
		_show_target(player.aimed_target)
