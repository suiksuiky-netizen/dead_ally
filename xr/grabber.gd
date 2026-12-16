extends Node3D

const PlayerInput = preload("res://xr/player_input.gd")

@export_range(0.05, 0.4) var reach := 0.15
@export_range(0.5, 3.0) var desktop_reach := 2.0

@onready var controls: PlayerInput = $"../../../Input"
@onready var hand := get_parent() as XRController3D
var held: RigidBody3D
var pressed := false
var offset: Transform3D


func _physics_process(_delta: float) -> void:
	if hand:
		update_grip(get_viewport().use_xr and controls.gripping(hand))
	else:
		update_grip(not get_viewport().use_xr and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
				and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))


func update_grip(down: bool) -> void:
	if down and not pressed:
		var candidate := find_object()
		if candidate and candidate.is_in_group("grabbable") and not candidate.has_meta("grabbed"):
			held = candidate
			held.set_meta("grabbed", true)
			offset = global_transform.affine_inverse() * held.global_transform
			if not hand:
				offset.origin = Vector3.FORWARD * 0.65
	pressed = down
	if not is_instance_valid(held):
		return
	var target := global_transform * offset
	if not down or held.global_position.distance_to(target.origin) > desktop_reach:
		release()
		return
	# Drive the dynamic body through physics so it still collides with scenery.
	held.linear_velocity = ((target.origin - held.global_position) * 25).limit_length(6)
	var rotation_error := (target.basis * held.global_basis.inverse()).get_rotation_quaternion()
	held.angular_velocity = (rotation_error.get_axis() * wrapf(rotation_error.get_angle(), -PI, PI) * 20).limit_length(12)


func find_object() -> RigidBody3D:
	var space := get_world_3d().direct_space_state
	if not hand:
		var ray := PhysicsRayQueryParameters3D.create(global_position,
				global_position - global_basis.z * desktop_reach, 3)
		return space.intersect_ray(ray).get("collider") as RigidBody3D
	var query := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = reach
	query.shape = sphere
	query.transform = global_transform
	query.collision_mask = 2
	for hit in space.intersect_shape(query):
		if hit.collider is RigidBody3D and not hit.collider.has_meta("grabbed"):
			return hit.collider
	return null


func release() -> void:
	if is_instance_valid(held):
		held.remove_meta("grabbed")
	held = null


func _exit_tree() -> void:
	release()
