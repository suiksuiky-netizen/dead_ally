# Architecture

## Current integration

The repository root is the Godot resource root. Godot uses Mobile with Vulkan and has OpenXR and XR shaders enabled. Headless checks override XR at launch. The original XR rig was tested on wireless Linux PCVR. Validate controller changes separately on hardware.

- `scenes/test_room.tscn` owns the environment and instances `xr/xr_player.tscn` at floor level. One Godot unit represents one meter.
- `xr/xr_player.gd` checks Godot’s startup OpenXR initialization and switches the main viewport and camera. The main viewport provides the desktop mirror where supported. Godot updates the head and hand transforms. `xr/controller.gd` hides untracked handles.
- `openxr_action_map.tres` contains Godot 4.8’s generated standard actions and interaction profiles. The player reads grip poses, primary sticks and grip actions.
- `rust/core` owns engine-independent data and rules. Its locomotion module filters stick input and maintains snap-turn state. Unit tests run without linking Godot.
- `rust/extension` builds a cdylib. It exposes per-player PlayerMotion instances and registers a reference-counted DeadAllyProbe and converts the core version into a Godot string. Keep engine objects and type conversions here.
- `native/` contains the extension manifest and generated shared libraries. The build script targets x86_64-unknown-linux-gnu and replaces each profile's library after a successful build.
- `tests/extension_smoke.gd` checks registration, construction and a method call through Godot's ClassDB. Update the expected version when bumping the core.
- `web/` reserves the TypeScript client. Godot skips Rust, web, documentation and editor tooling via .gdignore.

The locked godot-rust 0.5.6 bindings target 4.7, the latest bundled API in that crate. Godot 4.8 loads this API. Keep the project on 4.8. Full class generation is disabled to reduce build cost. Revisit this when adding engine classes outside the minimal set.

## Player

The reusable CharacterBody3D owns an upright capsule and a floor-level XROrigin3D. Keep the Origin unrotated relative to the body. Each physics tick, `xr/locomotion.gd` sweeps the capsule toward the horizontal head offset and subtracts that offset from Origin. This keeps the head centered during turns. Blocked physical motion shifts the virtual world relative to the tracking space. The capsule grows upward from the feet. Gravity and stick travel use move_and_slide.

`xr/player_input.gd` reads OpenXR or desktop input. Each tracked hand and the desktop camera has an `xr/grabber.gd` child. A grip edge selects a nearby rigid body or a desktop ray hit. One grabber owns each object until release, tracking loss or excessive separation. Velocity drives the object toward its target while physics resolves contacts.

Static scenery uses layer 1, grabbable rigid bodies use layer 2 and the grabbable group, and the player uses layer 3. Loose and held cubes collide with scenery and other cubes. The player ignores them to avoid feedback from held objects.

## Planned systems

The VR host owns authoritative state. Keep map identity separate from room templates so duplicated rooms and floors have distinct instances. Model permanent principal rooms, temporary ghost mirages and dynamic passages as proposed graph changes. Validate required destinations against the proposed topology. Godot supplies current visibility information for both eyes. Defer changes affecting visible space and recheck visibility before applying them. Reject changes that break reachability or remove permanent rooms.

An embedded HTTP server will serve a bundled TypeScript client to Android and iOS browsers on the LAN. WebSockets carry player intents and role-specific state. Keep hidden alliances private and validate actions on the host. No external service is required. An optional TV spectator view can consume a separate public state projection.

## Platform coverage

Only native Linux x86-64 PCVR has library build mappings today. Windows x86-64 PCVR, native Linux ARM64 Steam Frame and Android ARM64 Meta Quest each need toolchains, manifest entries, export configuration and device tests. Linux must run natively without Proton. All targets still need Vulkan, OpenXR and performance testing.
