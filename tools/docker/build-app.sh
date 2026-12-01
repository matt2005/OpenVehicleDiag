#!/usr/bin/env bash
# Builds the openvehiclediag app for one Rust target and exports it to /output.
# Usage: build-app.sh <rust-target>, e.g. x86_64-unknown-linux-gnu or
# i686-pc-windows-gnu (the 32-bit target J2534 drivers need).
set -euo pipefail

target=${1:?usage: build-app.sh <rust-target>}
output_dir=${OPENVEHICLEDIAG_OUTPUT_DIR:-/output}
target_dir=/project/target

if [[ ! -d "$output_dir" || ! -w "$output_dir" ]]; then
    echo "Create the output directory first: mkdir -p build/docker" >&2
    exit 1
fi

# app_rust is not a workspace member of anything, so without --target-dir cargo would put
# its output under app_rust/target and the export path below would not match.
cargo build --release --manifest-path app_rust/Cargo.toml --target "$target" --target-dir "$target_dir"

binary=openvehiclediag
if [[ $target == *windows* ]]; then
    binary=openvehiclediag.exe
fi
mkdir -p "$output_dir/$target"
cp "$target_dir/$target/release/$binary" "$output_dir/$target/$binary"
echo "Exported $output_dir/$target/$binary"

# The Windows exe must carry its C++ and unwind runtime inside itself (see the Dockerfile). A
# copied runtime DLL beside it would load a second unwinder next to the J2534 driver's, which
# aborts when the driver unwinds an exception. Fail the build if the exe still imports one.
if [[ $target == *windows* ]]; then
    objdump_tool="${target%%-*}-w64-mingw32-objdump"
    imports=$("$objdump_tool" -p "$output_dir/$target/$binary" | grep -i 'DLL Name' || true)
    for runtime in libstdc++-6.dll libgcc_s_dw2-1.dll libwinpthread-1.dll; do
        if grep -qi "$runtime" <<<"$imports"; then
            echo "$binary still imports $runtime; the runtime must link statically" >&2
            exit 1
        fi
    done
    echo "Imports of $binary:"
    echo "$imports"
fi
