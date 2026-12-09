#!/bin/bash

# Build binary with wasm-pack
wasm-pack build --target bundler --no-default-features

# Can optionally do light optimisation pass
# wasm-opt -O2 -o pkg/folkfriend_bg.wasm pkg/folkfriend_bg.wasm 

# Move to app
mkdir -p ../app/src/wasm/
cp pkg/* ../app/src/wasm/
