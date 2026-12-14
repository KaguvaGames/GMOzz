#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMOzz.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMOzz/source/GMOzz_gml/extensions/GMOzz
ssh macmini "cd ~/Github && tar cf - GMOzz/docs GMOzz/source/GMOzz_gml/scripts/GMOzz_API GMOzz/source/GMOzz_gml/scripts/ExtensionCore_api \
  $E/GMOzz.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMOzz_native.h \
  \$(ls -d $E/libGMOzz.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
