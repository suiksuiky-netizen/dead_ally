extends XROrigin3D

@onready var desktop: Camera3D = $DesktopCamera
@onready var headset: XRCamera3D = $Headset


func _ready() -> void:
	var xr := XRServer.find_interface("OpenXR")
	if xr == null or not xr.is_initialized():
		# Godot attempts initialization before scene startup unless XR is disabled.
		push_warning("OpenXR unavailable or disabled. Using desktop camera. Check runtime and --xr-mode.")
		get_viewport().use_xr = false
		desktop.make_current()
		return

	XRServer.primary_interface = xr
	headset.make_current()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	get_viewport().physics_object_picking = false
	get_viewport().use_xr = true
	print("OpenXR initialized. Render target ", xr.get_render_target_size(),
			", world scale ", XRServer.world_scale)
