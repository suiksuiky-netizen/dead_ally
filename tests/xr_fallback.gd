extends SceneTree


func _initialize() -> void:
	var room := preload("res://scenes/test_room.tscn").instantiate()
	root.add_child.call_deferred(room)
	await process_frame
	await process_frame
	var player: XROrigin3D = room.get_node("XRPlayer/Origin")
	if root.use_xr or root.get_camera_3d() != player.get_node("DesktopCamera"):
		push_error("Expected desktop rendering with --xr-mode off")
		quit(1)
		return
	for side in ["LeftHand", "RightHand"]:
		var hand: XRController3D = player.get_node(side)
		if hand.visible:
			push_error("Untracked controller visible: " + side)
			quit(1)
			return
	print("Dead Ally desktop fallback OK")
	quit()
