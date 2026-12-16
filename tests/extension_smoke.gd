extends SceneTree


func _initialize() -> void:
	if not ClassDB.can_instantiate("DeadAllyProbe"):
		push_error("DeadAllyProbe unavailable")
		quit(1)
		return
	var probe = ClassDB.instantiate("DeadAllyProbe")
	if not probe.has_method("core_version") or probe.core_version() != "0.1.0":
		push_error("Unexpected Rust core version")
		quit(1)
		return
	print("Dead Ally extension OK, core ", probe.core_version())
	quit()
