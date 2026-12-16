use godot::prelude::*;

struct DeadAlly;

#[gdextension]
unsafe impl ExtensionLibrary for DeadAlly {}

#[derive(GodotClass)]
#[class(base=RefCounted, init)]
struct DeadAllyProbe;

#[godot_api]
impl DeadAllyProbe {
    #[func]
    fn core_version(&self) -> GString {
        dead_ally_core::VERSION.into()
    }
}
