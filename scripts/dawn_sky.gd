extends "res://scripts/sunset.gd"

const RISE_SECONDS := 7.0
var dawn := ShaderMaterial.new()
var rise := 0.0


func _ready() -> void:
	super()
	environment.fog_sky_affect = 0.0
	dawn.shader = preload("res://shaders/dawn.gdshader")
	environment.sky.sky_material = dawn


func set_opening_light(_day: int) -> void:
	if transition != null:
		transition.kill()
	_set_rise(0.0)


func begin_sunrise() -> void:
	transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_method(_set_rise, 0.0, 1.0, RISE_SECONDS)


func _set_rise(value: float) -> void:
	rise = value
	# Keep the disk and the shadows on the same westward bearing.
	var direction := Vector3(-1.0, lerpf(0.035, 0.29, value), 0.0).normalized()
	dawn.set_shader_parameter("sun_direction", direction)
	dawn.set_shader_parameter("rise", value)
	sun.look_at(sun.global_position - direction, Vector3.UP)
	sun.light_color = Color("#ffcb92")
	sun.light_energy = 1.12 * value
	environment.ambient_light_color = Color("#c4c8ea").lerp(Color("#e6d7d3"), value)
	environment.ambient_light_energy = lerpf(0.55, 0.66, value)
	environment.fog_light_color = Color("#8c849b").lerp(Color("#e8ac8d"), value)
	environment.fog_density = 0.0034
