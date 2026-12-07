extends WorldEnvironment


func _ready() -> void:
	var afternoon := Environment.new()
	afternoon.background_mode = Environment.BG_SKY
	afternoon.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	afternoon.ambient_light_color = Color("#b5b9ca")
	afternoon.ambient_light_energy = 0.58
	afternoon.fog_enabled = true
	afternoon.fog_light_color = Color("#c69f89")
	afternoon.fog_density = 0.0022
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#486d87")
	sky_material.sky_horizon_color = Color("#f7c69e")
	sky_material.ground_horizon_color = Color("#f7c69e")
	sky_material.ground_bottom_color = Color("#9b807c")
	sky_material.sky_curve = 0.16
	sky_material.sun_angle_max = 20.0
	sky_material.sun_curve = 0.16
	var sky := Sky.new()
	sky.sky_material = sky_material
	afternoon.sky = sky
	environment = afternoon

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-12.0, -131.0, 0.0)
	sun.light_color = Color("#ffd0a1")
	sun.light_energy = 1.09
	sun.light_angular_distance = 0.55
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 87.0
	sun.shadow_bias = 0.11
	sun.shadow_normal_bias = 1.6
	add_child(sun)
