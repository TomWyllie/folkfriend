#!/bin/bash

# Build binary with wasm-pack
wasm-pack build --target bundler --release --no-default-features

# Optimise for size (similar to -O3)
wasm-opt -Oz -o pkg/folkfriend_bg.wasm pkg/folkfriend_bg.wasm 

# Move to app
mkdir -p ../app/src/wasm/
cp pkg/* ../app/src/wasm/
