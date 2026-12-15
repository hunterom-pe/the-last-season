extends "res://scripts/day_zero.gd"

const DIRECTIONS := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
const SIGHTS := {&"east": 90.0, &"saddle": 184.0, &"sunrise": 270.0}

@onready var bearing: Label = $ArrivalHUD/Bearing


func _ready() -> void:
	lookout.build_compass()
	super()


func _restart() -> void:
	super()
	bearing.hide()


func _physics_process(delta: float) -> void:
	super(delta)
	if not bearing.visible:
		return
	var degrees := roundi(_heading()) % 360
	var cardinal: String = DIRECTIONS[roundi(degrees / 45.0) % 8]
	bearing.text = "%s   %03d°" % [cardinal, degrees]
	if shift.current().get("target") in SIGHTS:
		_show_target(_sight() if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else &"")


func _heading() -> float:
	var forward: Vector3 = -player.camera.global_basis.z
	return wrapf(rad_to_deg(atan2(forward.x, -forward.z)), 0.0, 360.0)


func _sight() -> StringName:
	var target: StringName = shift.current().get("target", &"")
	if not SIGHTS.has(target) or not lookout.on_front_deck(player.global_position):
		return &""
	if target == &"sunrise" and sky.rise < 0.95:
		return &""
	var forward: Vector3 = -player.camera.global_basis.z
	if forward.y < -0.08 or forward.y > 0.53:
		return &""
	return target if absf(_heading() - SIGHTS[target]) <= 9.0 else &""


func _interact(target: StringName) -> void:
	if shift.current().get("target") in SIGHTS:
		target = _sight()
	if not _can_use(target):
		return
	super(target)
	if target == &"compass":
		bearing.show()
	elif target == &"sunrise":
		bearing.hide()
	elif target == &"saddle":
		sky.begin_sunrise()
