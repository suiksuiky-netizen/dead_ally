extends XRController3D

var last_status := ""


func _process(_delta: float) -> void:
	if not get_viewport().use_xr:
		visible = false
		return
	var device := XRServer.get_tracker(tracker) as XRPositionalTracker
	var selected := tracked_pose(device)
	if selected != &"" and pose != selected:
		pose = selected
	visible = selected != &"" and get_has_tracking_data()

	var profile := device.profile if device else "unregistered"
	var status := "%s pose=%s" % [profile, pose if visible else "untracked"]
	if status != last_status:
		print("OpenXR ", tracker, " ", status)
		last_status = status


func tracked_pose(device: XRPositionalTracker) -> StringName:
	# Some runtimes provide an aim pose before the grip pose becomes active.
	if device:
		for candidate: StringName in [&"grip", &"aim", &"default"]:
			if device.has_pose(candidate) and device.get_pose(candidate).has_tracking_data:
				return candidate
	return &""
