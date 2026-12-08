extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	change_scene_to_file("res://scenes/night_watch.tscn")
	await scene_changed
	var world = current_scene
	var sky = world.sky
	_check(world.day == 4 and world.lookout.extra_mug.visible and world.basin_chart_active, "Direct night entry preserves the cab history")
	world.player.interacted.emit(&"survey")
	_check(world.shift.matches(&"radio") and sky.darkness == 0.0, "The deck cannot skip the evening call")
	world.player.interacted.emit(&"radio")
	sky.transition.custom_step(7.0)
	_check(sky.darkness > 0.1 and sky.darkness < 0.9, "Stars fade in during the watch")
	world.player.restart_requested.emit()
	_check(sky.darkness == 0.0 and world.shift.matches(&"radio"), "Restart cancels a fading sky")
	world.player.interacted.emit(&"radio")
	sky.transition.custom_step(60.0)
	_check(is_equal_approx(sky.darkness, 1.0) and world.shift.matches(&"survey"), "Lingering at night keeps the deck duty open")
	world.player.interacted.emit(&"log")
	_check(world.shift.matches(&"survey"), "The night log requires a deck sweep")
	world.player.interacted.emit(&"survey")
	world.player.interacted.emit(&"log")
	_check(world.shift.is_complete() and current_scene == world, "Logging visibility finishes the watch and leaves exploration open")
	quit(failures)


func _check(ok: bool, description: String) -> void:
	if ok:
		print("PASS ", description)
	else:
		push_error(description)
		failures += 1
