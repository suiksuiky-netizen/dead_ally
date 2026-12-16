# Dead Ally

An asymmetric VR horror game. One investigator identifies ghost types to exorcise them. Other players join from their phones as hostile ghosts or secret allies.

The main scene is a 10 × 10 m OpenXR tracking room with a desktop fallback.

## Build on CachyOS Linux x86-64

Use Godot 4.8 standard precision, a native C linker (base-devel), Bash and stable Rust with Cargo. Tested with Rust 1.100.1. If rustup has no toolchain, run `rustup default stable`. The first build downloads crates.

Run from the repository root before opening the editor.

```bash
./build-linux.sh
godot --headless --xr-mode off --import
godot --headless --xr-mode off --script tests/extension_smoke.gd
```

Expect `Dead Ally extension OK, core 0.1.0` and exit code zero. Import registers the extension on fresh checkouts. Allow the editor to open local sockets. These tests run without a headset.

Open with `godot --editor --xr-mode off` for desktop work. Restart the editor after rebuilding to load the new library. Run `./build-linux.sh release` for the optimized library. The editor uses debug even after a release build. Neither command exports the game.

In VS Code, open the repository root. Ctrl+Shift+B builds Linux debug. Run Task also offers Linux release, Test Rust core and Test Godot extension. The extension test builds debug and imports first.

## Rust checks

```bash
cd rust
cargo test --locked -p dead-ally-core
cargo fmt --all --check
cargo clippy --locked --workspace --all-targets -- -D warnings
```

See [architecture](docs/architecture.md) for module boundaries, future systems and platform coverage.

## Run the tracking room

After the debug build and import above, start SteamVR, connect the Steam Frame and wake both controllers. Make sure SteamVR is the active OpenXR runtime and the physical play area is clear. From the repository root run `godot --xr-mode on`. Alternatively, open `godot --editor` and press F5.

Check the console for the runtime name, render target and grip tracking messages. Look around and lean to check rotation and parallax. The short floor marks are one meter apart. Move and rotate each controller independently. The left handle is cyan, the right is orange and the white tips show orientation. Check the desktop window for Godot's XR mirror where supported. Virtual walls block the player capsule. They do not mark your physical play boundary.

Run `godot --xr-mode off` for the desktop controls. If XR initialization fails, inspect the loader output before the fallback warning. Restart the game after fixing runtime connectivity.

Run `godot --headless --xr-mode off --script tests/xr_fallback.gd` to check camera selection and hidden controllers without a headset.

## Player controls

| Action | OpenXR | Desktop |
| --- | --- | --- |
| Walk | Left primary stick, relative to head yaw | WASD relative to view |
| Turn | Right primary stick horizontally | Click to capture, move mouse to look, Esc to free cursor |
| Pick up | Move either handle close and hold grip | Aim the center of the view at a cube within 2 m and hold left click |
| Drop | Release grip | Release left click |

Open `xr/xr_player.tscn` to tune the root's speed (2 m/s), dead zone (0.2), head clearance (0.1 m), snap angle (30°) and smooth turn toggle and rate (75°/s). Return the stick to neutral between snaps. The Input node exposes the two `primary` action names, `grip` threshold, `grip_click` button and mouse sensitivity. Choose actions of matching types from `openxr_action_map.tres`. Each Grabber exposes reach.

Try the three small cubes on the table. Lift one, turn, release it and check that it settles. Walk toward each wall using the stick or WASD. With a headset, check that crouching and a small physical step in clear space keep the floor stable, then turn after stepping off center and verify the view pivots in place. Repeat with smooth turn enabled. Use a floor-level tracking origin.

After import, run the headless physics test with simulated camera offsets, keyboard input and grabs.

```bash
godot --headless --xr-mode off --fixed-fps 60 --script tests/player_smoke.gd
```
