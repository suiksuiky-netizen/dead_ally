extends Node

@export var move_action: StringName = &"primary"
@export var turn_action: StringName = &"primary"
@export var grip_action: StringName = &"grip"
@export var grip_button: StringName = &"grip_click"
@export_range(0.1, 1.0) var grip_threshold := 0.55
@export_range(0.001, 0.01) var mouse_sensitivity := 0.003

@onready var left: XRController3D = $"../Origin/LeftHand"
@onready var right: XRController3D = $"../Origin/RightHand"
@onready var desktop: Camera3D = $"../Origin/DesktopCamera"


func movement() -> Vector2:
	if get_viewport().use_xr:
		return left.get_vector2(move_action) if left.get_has_tracking_data() else Vector2.ZERO
	return Vector2(
		int(Input.is_physical_key_pressed(KEY_D)) - int(Input.is_physical_key_pressed(KEY_A)),
		int(Input.is_physical_key_pressed(KEY_W)) - int(Input.is_physical_key_pressed(KEY_S)))


func turn_axis() -> float:
	if get_viewport().use_xr and right.get_has_tracking_data():
		return right.get_vector2(turn_action).x
	return 0.0


func gripping(hand: XRController3D) -> bool:
	return hand.get_has_tracking_data() and (
		hand.get_float(grip_action) >= grip_threshold or hand.is_button_pressed(grip_button))


func _unhandled_input(event: InputEvent) -> void:
	if get_viewport().use_xr:
		return
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		desktop.rotation.y -= event.screen_relative.x * mouse_sensitivity
		desktop.rotation.x = clampf(desktop.rotation.x - event.screen_relative.y * mouse_sensitivity,
				-1.5, 1.5)
