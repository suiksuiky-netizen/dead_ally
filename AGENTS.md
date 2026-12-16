# Dead Ally contributor guide

Read README.md and docs/architecture.md before changing module boundaries. Development uses CachyOS Linux, Godot 4.8, Vulkan Mobile and OpenXR.

## Scope and constraints

- One VR investigator identifies and exorcises ghost types. Phone players control hostile ghosts or hidden allies.
- Preserve native Linux x86-64 PCVR and ARM64 Steam Frame support without Proton. Also target Windows x86-64 PCVR and Android ARM64 Quest.
- Future modular labyrinth changes must preserve principal rooms and required paths. Never change visible space, including mirages, passages and duplicated rooms or floors.
- Future TypeScript clients must work in Android and iOS browsers via embedded LAN HTTP and WebSockets. Avoid mandatory external services. TV spectating is optional.
- Keep gameplay, generation, locomotion and networking out of foundation work unless explicitly requested.

## Conventions

- Prefer Rust. Keep core types free of Godot APIs. Put engine bindings and conversions in rust/extension. Use GDScript for concise engine integration and smoke tests.
- Use rustfmt, snake_case files and functions, PascalCase types and Godot classes. Use typed GDScript where practical. Keep scene tree access on the Godot main thread.
- Test core behavior independently. Run README checks and the headless smoke test after binding changes. Report platform and device testing gaps.
- Track Cargo.lock and Godot UID sidecars. Exclude binaries, caches, local editor state and exports. Keep manifest paths in sync with build outputs.
- Do not commit or push without explicit authorization.
