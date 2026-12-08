#!/usr/bin/env bash
# Stage 10 — VSG SDK into ~/Packages/vsg, using Chrono 10's own build script
# (pins VSG 1.1.11, vsgXchange 1.1.7, vsgImGui 0.7.0, assimp, draco, glslang).
. "$(dirname "$0")/common.sh"
VSG=$HOME/Packages/vsg
if [ -f "$VSG/lib/cmake/vsg/vsgConfig.cmake" ]; then echo "VSG already at $VSG"; exit 0; fi

W=$(mktemp -d /tmp/vsgbuild.XXXX)
cd "$W"
wget -q https://raw.githubusercontent.com/projectchrono/chrono/10.0.0/contrib/build-scripts/linux/buildVSG.sh
sed -i 's/^BUILDDEBUG=ON/BUILDDEBUG=OFF/' buildVSG.sh      # Release only; halves the time
say "building VSG in $W (Ninja Multi-Config)"
bash ./buildVSG.sh "$VSG"
[ -f "$VSG/lib/cmake/vsg/vsgConfig.cmake" ] || die "VSG install missing vsgConfig.cmake"
rm -rf "$W"
say "VSG OK: $VSG"
