# Dead Ally

An asymmetric VR horror game. One investigator identifies ghost types to exorcise them. Other players join from their phones as hostile ghosts or secret allies.

This foundation validates Godot ↔ Rust integration. There is no main scene or playable build yet.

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
