extends Node3D

const START := Vector2(-4.4, 35.0)
const Ridge = preload("res://scripts/ridge.gd")

@onready var player = $Player
@onready var hud = $ArrivalHUD


func _ready() -> void:
	player.restart_requested.connect(_restart)
	player.log_inspected.connect(hud.complete_arrival)
	player.interaction_target_changed.connect(hud.show_interaction)
	_return_to_trailhead()


func _physics_process(_delta: float) -> void:
	if player.position.y < -18.0 or Vector2(player.position.x, player.position.z).length() > 85.0:
		_return_to_trailhead()


func _return_to_trailhead() -> void:
	player.reset_at(Vector3(START.x, Ridge.height_at(START.x, START.y) + 0.12, START.y))


func _restart() -> void:
	player.inspection_complete = false
	hud.reset_objective()
	_return_to_trailhead()
