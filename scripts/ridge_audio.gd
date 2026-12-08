extends Node

const EARTH := [preload("res://audio/earth1.wav"), preload("res://audio/earth2.wav")]
const BOARDS := [preload("res://audio/boards1.wav"), preload("res://audio/boards2.wav")]

@onready var player = $"../Player"
@onready var tower = $"../Lookout"
var wind := AudioStreamPlayer.new()
var boot := AudioStreamPlayer.new()
var distance := 0.0
var foot := 0


func _ready() -> void:
	wind.stream = preload("res://audio/pine_wind.wav")
	wind.volume_db = -16.0
	add_child(wind)
	add_child(boot)
	boot.volume_db = -7.0
	wind.play()
	player.walked.connect(_walked)


func _process(delta: float) -> void:
	var p: Vector3 = tower.to_local(player.global_position)
	var indoors: bool = absf(p.x) < 2.48 and absf(p.z) < 2.48 and absf(p.y - tower.DECK) < 0.5
	wind.volume_db = move_toward(wind.volume_db, -26.0 if indoors else -16.0, 10.0 * delta)


func _walked(previous: Vector3, current: Vector3) -> void:
	var travel := Vector2(current.x - previous.x, current.z - previous.z).length()
	if not player.is_on_floor() or travel < 0.001:
		distance = 0.0
		return
	distance += travel
	var stride := 1.95 if Input.is_action_pressed("sprint") else 1.6
	if distance < stride:
		return
	distance -= stride
	var probe := PhysicsRayQueryParameters3D.create(current + Vector3.UP * 0.15, current + Vector3.DOWN * 0.4, 1)
	var hit: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(probe)
	var floor_body := hit.get("collider") as Node
	var wooden := floor_body != null and floor_body.is_in_group("wooden_floor")
	boot.stream = BOARDS[foot] if wooden else EARTH[foot]
	foot = 1 - foot
	boot.play()
