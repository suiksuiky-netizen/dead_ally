extends CharacterBody3D

const PlayerInput = preload("res://xr/player_input.gd")
const PlayerOrigin = preload("res://xr/xr_player.gd")

@export_range(0, 6) var speed := 2.0
@export_range(0, 0.5) var dead_zone := 0.2
@export var smooth_turn := false
@export_range(15, 90, 5) var snap_degrees := 30.0
@export_range(15, 180) var degrees_per_second := 75.0
@export_range(0, 0.25) var head_clearance := 0.1

@onready var origin: PlayerOrigin = $Origin
@onready var collider: CollisionShape3D = $Capsule
@onready var controls: PlayerInput = $Input
var motion := PlayerMotion.new()


func _physics_process(delta: float) -> void:
	var camera := origin.headset if get_viewport().use_xr else origin.desktop
	follow_head(camera.position)
	var turn := motion.movement(Vector2(controls.turn_axis(), 0), dead_zone).x
	rotate_y(-deg_to_rad(motion.turn_degrees(turn, smooth_turn, snap_degrees,
			degrees_per_second * delta)))

	var stick := motion.movement(controls.movement(), dead_zone)
	var forward := -camera.global_basis.z.slide(Vector3.UP).normalized()
	var walk := (forward * stick.y + forward.cross(Vector3.UP) * stick.x) * speed
	velocity.x = walk.x
	velocity.z = walk.z
	velocity.y = 0.0 if is_on_floor() else velocity.y + get_gravity().y * delta
	move_and_slide()


func follow_head(local_head: Vector3) -> void:
	var capsule: CapsuleShape3D = collider.shape
	capsule.height = maxf(capsule.radius * 2, local_head.y + head_clearance)
	collider.position.y = capsule.height * 0.5
	# Consume the physical offset once. A blocked sweep shifts the tracking
	# origin back so the camera stays centered inside the capsule.
	var offset := (origin.position + local_head).slide(Vector3.UP)
	if offset.length_squared() > 0.00000001:
		var hit := move_and_collide(global_basis * offset)
		if hit:
			move_and_collide(hit.get_remainder().slide(hit.get_normal()))
		origin.position -= offset
