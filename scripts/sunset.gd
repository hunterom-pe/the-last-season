extends WorldEnvironment

const DAYLIGHT := [
	Vector3(-33.0, -119.0, 0.0), Color("#fff3dd"), 1.10, Color("#c1ccde"), 0.65,
	Color("#749eb9"), Color("#f4d1a6"), Color("#c9b99f"), 0.0020,
]
const SUNSET := [
	Vector3(-12.0, -131.0, 0.0), Color("#ffd0a1"), 1.09, Color("#b5b9ca"), 0.58,
	Color("#486d87"), Color("#f7c69e"), Color("#c69f89"), 0.0022,
]
const DUSK := [
	Vector3(-2.0, -139.0, 0.0), Color("#f3a080"), 0.28, Color("#ababd6"), 0.48,
	Color("#343c66"), Color("#b98e9d"), Color("#8d849f"), 0.0032,
]
const DUSK_DURATION := 6.0

var sky_material := ProceduralSkyMaterial.new()
var sun: DirectionalLight3D
var transition: Tween


func _ready() -> void:
	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.fog_enabled = true
	sky_material.ground_bottom_color = Color("#9b807c")
	sky_material.sky_curve = 0.16
	sky_material.sun_angle_max = 20.0
	sky_material.sun_curve = 0.16
	environment.sky = Sky.new()
	environment.sky.sky_material = sky_material

	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.light_angular_distance = 0.55
	sun.directional_shadow_max_distance = 87.0
	sun.shadow_bias = 0.11
	sun.shadow_normal_bias = 1.6
	add_child(sun)


func set_opening_light(day: int) -> void:
	if transition != null:
		transition.kill()
	var opening := SUNSET if day == 0 else DAYLIGHT
	_apply_light(opening, false)


func settle_into_dusk() -> void:
	transition = create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE)
	_apply_light(DUSK, true)


func _apply_light(preset: Array, animate: bool) -> void:
	_set_light_property(sun, "rotation_degrees", preset[0], animate)
	_set_light_property(sun, "light_color", preset[1], animate)
	_set_light_property(sun, "light_energy", preset[2], animate)
	_set_light_property(environment, "ambient_light_color", preset[3], animate)
	_set_light_property(environment, "ambient_light_energy", preset[4], animate)
	_set_light_property(sky_material, "sky_top_color", preset[5], animate)
	_set_light_property(sky_material, "sky_horizon_color", preset[6], animate)
	_set_light_property(sky_material, "ground_horizon_color", preset[6], animate)
	_set_light_property(environment, "fog_light_color", preset[7], animate)
	_set_light_property(environment, "fog_density", preset[8], animate)


func _set_light_property(target: Object, property: String, value: Variant, animate: bool) -> void:
	if animate:
		transition.tween_property(target, property, value, DUSK_DURATION)
	else:
		target.set(property, value)
