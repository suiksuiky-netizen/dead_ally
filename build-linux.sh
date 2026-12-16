#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
target=x86_64-unknown-linux-gnu
profile=${1:-debug}
case "$profile" in
    debug) args=() ;;
    release) args=(--release) ;;
    *) echo "Usage: $0 [debug|release]" >&2; exit 2 ;;
esac
cargo build --locked --manifest-path rust/Cargo.toml --target-dir rust/target \
    --target "$target" -p dead-ally-extension "${args[@]}"
output="native/libdead_ally_extension.$profile.so"
cp "rust/target/$target/$profile/libdead_ally_extension.so" "$output.tmp"
mv "$output.tmp" "$output"
