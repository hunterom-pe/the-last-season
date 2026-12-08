extends "res://scripts/sunset.gd"

const DARKEN_SECONDS := 14.0
const MOON_DIRECTION := Vector3(-0.32, 0.46, 0.84)
var evening_sky := ShaderMaterial.new()
var darkness := 0.0


func _ready() -> void:
	super()
	environment.fog_sky_affect = 0.0
	evening_sky.shader = preload("res://shaders/night_watch.gdshader")
	evening_sky.set_shader_parameter("moon_direction", MOON_DIRECTION.normalized())
	environment.sky.sky_material = evening_sky


func set_opening_light(_day: int) -> void:
	if transition != null:
		transition.kill()
	sun.look_at(sun.global_position - MOON_DIRECTION, Vector3.UP)
	_set_darkness(0.0)


func begin_watch() -> void:
	transition = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	transition.tween_method(_set_darkness, 0.0, 1.0, DARKEN_SECONDS)


func _set_darkness(value: float) -> void:
	darkness = value
	evening_sky.set_shader_parameter("night", value)
	sun.light_color = Color("#e5b4aa").lerp(Color("#bed7ff"), value)
	sun.light_energy = lerpf(0.43, 0.32, value)
	environment.ambient_light_color = Color("#c5b7cc").lerp(Color("#8fa8d6"), value)
	environment.ambient_light_energy = lerpf(0.52, 0.38, value)
	environment.fog_light_color = Color("#998b9f").lerp(Color("#48556f"), value)
	environment.fog_density = lerpf(0.0032, 0.005, value)
