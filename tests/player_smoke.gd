extends SceneTree

var failed := false


func check(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		failed = true


func _initialize() -> void:
	var room := preload("res://scenes/test_room.tscn").instantiate()
	var player = room.get_node("XRPlayer")
	player.position.y = 0.5
	root.add_child.call_deferred(room)
	for tick in 45:
		await physics_frame
	check(player.is_on_floor() and absf(player.position.y) < 0.01, "Gravity and floor")
	var camera: Camera3D = root.get_camera_3d()
	camera.position = Vector3(0.3, 1.1, 0)
	await physics_frame
	check(is_equal_approx(player.position.x, 0.3), "Room-scale body follow")
	check(is_equal_approx(camera.global_position.x, 0.3), "Physical offset applied once")
	check(is_equal_approx(player.collider.shape.height, 1.2), "Crouching")
	player.rotate_y(PI / 2)
	check(is_equal_approx(camera.global_position.x, 0.3), "Head pivot")
	player.rotation.y = 0
	camera.position = Vector3(0, 1.65, 0)
	await physics_frame
	var block: RigidBody3D = room.get_node("RedBlock")
	camera.look_at(block.global_position)
	var grabber = camera.get_node("Grabber")
	grabber.set_physics_process(false)
	for tick in 20:
		grabber.update_grip(true)
		await physics_frame
	check(grabber.held == block and block.position.y > 1.2, "Desktop grab and lift")
	grabber.update_grip(false)
	check(not block.has_meta("grabbed"), "Release ownership")
	var hand = player.get_node("Origin/LeftHand/Grabber")
	hand.set_physics_process(false)
	hand.global_position = block.global_position
	hand.update_grip(true)
	check(hand.held == block, "Proximity grip")
	hand.update_grip(false)
	camera.rotation = Vector3(0, -PI / 2, 0)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_W
	key.pressed = true
	Input.parse_input_event(key)
	for tick in 170:
		await physics_frame
	key.pressed = false
	Input.parse_input_event(key)
	check(player.position.x > 4.7 and player.position.x < 4.76, "Head-relative W stops at wall")
	check(block.position.y < 1.1, "Released block falls")
	if not failed:
		print("Dead Ally player OK")
	quit(1 if failed else 0)
