#!/bin/bash
# Copies the repo's sources (no build outputs) from this laptop to the Ubuntu VM (~/Github/GMOzz).
set -e
cd "$(dirname "$0")/../../.."
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude='*.wasm' --exclude=.git --exclude=_dl GMOzz | ssh ubuntuvm 'mkdir -p ~/Github && cd ~/Github && tar xf -' 2>/dev/null
