#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMOzz.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMOzz/source/GMOzz_gml/extensions/GMOzz/source; O=/tmp/gmozz_wasm; rm -rf $O; mkdir -p $O; cd $O
T=$S/third_party
INC="-isystem $T/ozz/include -isystem $T/ozz/src -isystem $T/cgltf -I$S -I$S/src -I$S/src/native -I$S/src/include -I$S/code_gen"
# -msse4.1: ozz has no WebAssembly version of its maths, but Emscripten turns its SSE one into WebAssembly SIMD
F="-O2 -DNDEBUG -msimd128 -msse4.1 -ffp-contract=off -fno-exceptions -fno-rtti -std=c++17 -fvisibility=hidden -ffunction-sections -fdata-sections"
export INC F
find $T/ozz/src -name '*.cc' | xargs -P 4 -I{} sh -c 'em++ $F -w $INC -c $1 -o tp_$(echo $1 | md5 | cut -c1-12).o' _ {}
printf '%s\n' $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ $F -Wall -Wextra -Wno-unused-parameter $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMOzzInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMOzz.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMOzz.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmozz_wasm/GMOzz.wasm _work/web/
python tools/web/make_web.py _work/web/GMOzz.wasm
python tools/web/make_web.py --yy
