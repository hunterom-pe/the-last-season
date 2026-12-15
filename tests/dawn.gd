extends SceneTree

var failures := 0
var world


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	change_scene_to_file("res://scenes/night_watch.tscn")
	await scene_changed
	var next := InputEventAction.new()
	next.action = &"next_day"
	next.pressed = true
	current_scene._unhandled_input(next)
	await process_frame
	_check(current_scene.day == 4, "Rest requires the night log")
	for target in [&"radio", &"survey", &"log"]:
		current_scene.player.interacted.emit(target)
	current_scene._unhandled_input(next)
	await scene_changed
	world = current_scene
	_check(world.day == 5 and world.lookout.extra_mug.visible and world.basin_chart_active, "Dawn keeps the two mugs and basin sheet")
	_check(world.shift.matches(&"compass") and not world.bearing.visible, "Start at the compass")
	_look(270)
	_check(world.shift.matches(&"compass") and world.sky.rise == 0.0, "No early sunrise")
	world.player.interacted.emit(&"compass")
	_look(90)
	_check(world.shift.matches(&"east"), "No bearings from inside the cab")
	_deck()
	_look(270)
	_look(90, -0.8)
	_check(world.shift.matches(&"east"), "West and the deck boards cannot stand in for east")
	_look(90)
	_check(world.shift.matches(&"saddle") and world.sky.rise == 0.0, "East comes first")
	_look(184)
	world.sky.transition.custom_step(3.0)
	_look(270)
	_check(world.shift.matches(&"sunrise") and world.sky.rise > 0.0, "Sun must clear the ridge before the observation")
	world.player.restart_requested.emit()
	_check(world.sky.rise == 0.0 and not world.bearing.visible and world.shift.index == 0, "Restart cancels dawn")
	_deck()
	world.player.interacted.emit(&"compass")
	_look(90)
	_look(184)
	world.sky.transition.custom_step(20.0)
	_check(world.sky.sun.global_basis.z.x < -0.9 and world.sky.rise == 1.0, "Light comes from the west")
	_look(90)
	world.player.interacted.emit(&"log")
	_check(world.shift.matches(&"sunrise"), "Waiting and looking east leave the sighting open")
	_look(270)
	_check(world.shift.matches(&"log"), "Western observation unlocks the log")
	world.player.interacted.emit(&"log")
	_check(world.shift.is_complete(), "Log completes dawn")
	world.player.restart_requested.emit()
	_check(world.sky.rise == 0.0 and world.shift.index == 0, "Replay restores first light")
	quit(failures)


func _deck() -> void:
	world.player.position = Vector3(-1.24, 8.16, -7.92)


func _look(degrees: float, pitch := 0.18) -> void:
	world.player.rotation.y = -deg_to_rad(degrees)
	world.player.camera.rotation.x = pitch
	world.player.interacted.emit(&"")


func _check(ok: bool, description: String) -> void:
	if ok:
		print("PASS ", description)
	else:
		push_error(description)
		failures += 1
