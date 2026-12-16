/// Rescale the radial dead zone, limiting diagonals to walking speed.
pub fn movement(x: f32, y: f32, dead_zone: f32) -> [f32; 2] {
    let length = x.hypot(y);
    if length <= dead_zone {
        return [0.0; 2];
    }
    let scale = (length.min(1.0) - dead_zone) / ((1.0 - dead_zone) * length);
    [x * scale, y * scale]
}

#[derive(Default)]
pub struct Turn {
    latched: bool,
}

impl Turn {
    /// Signed degrees for this tick. Snap turns rearm close to neutral.
    pub fn step(&mut self, axis: f32, smooth: bool, snap: f32, smooth_step: f32) -> f32 {
        if smooth {
            self.latched = false;
            return axis * smooth_step;
        }
        if axis.abs() < 0.25 {
            self.latched = false;
        }
        if !self.latched && axis.abs() >= 0.65 {
            self.latched = true;
            return axis.signum() * snap;
        }
        0.0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn radial_speed() {
        assert_eq!(movement(0.1, 0.1, 0.2), [0.0; 2]);
        let [x, y] = movement(1.0, -1.0, 0.2);
        assert!((x.hypot(y) - 1.0).abs() < 1e-6);
        assert!((movement(0.6, 0.0, 0.2)[0] - 0.5).abs() < 1e-6);
    }

    #[test]
    fn turn_requires_recentering() {
        let mut turn = Turn::default();
        for (axis, expected) in [(0.8, 30.), (1., 0.), (0.4, 0.), (0., 0.), (-0.8, -30.)] {
            assert_eq!(turn.step(axis, false, 30., 2.), expected);
        }
        assert_eq!(turn.step(-0.5, true, 30., 2.), -1.);
    }
}
