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

#[derive(GodotClass)]
#[class(base=RefCounted, init)]
struct PlayerMotion {
    turn: dead_ally_core::locomotion::Turn,
}

#[godot_api]
impl PlayerMotion {
    #[func]
    fn movement(&self, stick: Vector2, dead_zone: f32) -> Vector2 {
        let [x, y] =
            dead_ally_core::locomotion::movement(stick.x, stick.y, dead_zone.clamp(0., 0.95));
        Vector2::new(x, y)
    }

    #[func]
    fn turn_degrees(&mut self, axis: f32, smooth: bool, snap: f32, smooth_step: f32) -> f32 {
        self.turn.step(axis, smooth, snap, smooth_step)
    }
}
