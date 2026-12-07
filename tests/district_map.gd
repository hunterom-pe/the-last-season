extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	change_scene_to_file("res://scenes/day_two.tscn")
	await scene_changed
	var day = current_scene
	var tower = day.lookout
	var player = day.player
	var camera: Camera3D = player.camera
	var frame: MeshInstance3D = tower.map_frame
	var local_chart: Texture2D = tower.map_surface.albedo_texture
	_check(local_chart == tower.RIDGE_CHART and tower.extra_mug.visible, "Direct entry restores the Day Two opening")
	player.interacted.emit(&"map")
	await process_frame
	_check(day.shift.index == 0 and tower.map_surface.albedo_texture == local_chart, "Checking early leaves the morning call available")

	camera.look_at(frame.global_position, Vector3.UP)
	player.interacted.emit(&"radio")
	await _frames()
	_check(tower.map_surface.albedo_texture == local_chart, "Visible chart survives the radio trigger")
	# Keep one frame corner in sight with the middle of the sheet offscreen.
	var corner := frame.to_global(frame.get_aabb().get_endpoint(7))
	for i in 200:
		camera.rotate_y(deg_to_rad(-0.5))
		if camera.is_position_in_frustum(corner) and not camera.is_position_in_frustum(frame.global_position):
			break
	_check(camera.is_position_in_frustum(corner) and not camera.is_position_in_frustum(frame.global_position), "Chart edge is visible")
	await _frames()
	_check(tower.map_surface.albedo_texture == local_chart, "A visible edge postpones the swap")
	player.restart_requested.emit()
	await _frames()
	_check(day.shift.index == 0 and tower.map_surface.albedo_texture == local_chart, "Restart cancels a pending swap")

	player.interacted.emit(&"radio")
	await _frames()
	_check(tower.map_surface.albedo_texture == tower.BASIN_CHART, "Offscreen chart changes to the basin")
	player.interacted.emit(&"map")
	_check(day.shift.matches(&"survey"), "The changed map cannot skip the field bearing")
	for target in [&"survey", &"map", &"radio", &"log"]:
		player.interacted.emit(target)
	_check(day.shift.is_complete() and tower.map_surface.albedo_texture == tower.BASIN_CHART, "Completed report keeps the basin sheet")
	player.restart_requested.emit()
	await _frames()
	_check(day.shift.index == 0 and tower.map_surface.albedo_texture == local_chart and tower.extra_mug.visible, "Restart restores local sheet, both mugs and opening call")
	quit(failures)


func _frames() -> void:
	for i in 4:
		await process_frame


func _check(ok: bool, description: String) -> void:
	if ok:
		print("PASS ", description)
	else:
		push_error(description)
		failures += 1
