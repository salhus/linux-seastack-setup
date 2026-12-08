#!/usr/bin/env bash
# Stage 10 — VSG SDK pinned for Chrono 10 into ~/Packages/vsg-chrono10, using Chrono 10's own
# build script (VSG 1.1.11, vsgXchange 1.1.7, vsgImGui 0.7.0, assimp, draco, glslang).
# Chrono 10 does not compile against VSG >= 1.1.15 (vsg::Data::Layout removed), while Chrono main
# needs 1.1.15 — so chrono10 gets its own copy. ~/Packages/vsg stays the global SDK (bashrc) for
# chrono-main/chrono-dev. If ~/Packages/vsg already IS 1.1.11, it is symlinked instead of rebuilt.
. "$(dirname "$0")/common.sh"
PIN=1.1.11
VSG=$HOME/Packages/vsg-chrono10
GLOBAL=$HOME/Packages/vsg
vsg_version() { sed -n 's/^set(PACKAGE_VERSION "\([0-9.]*\)")/\1/p' "$1/lib/cmake/vsg/vsgConfigVersion.cmake" 2>/dev/null; }

if [ "$(vsg_version "$VSG")" = "$PIN" ]; then echo "VSG $PIN already at $VSG"; exit 0; fi
if [ ! -e "$VSG" ] && [ "$(vsg_version "$GLOBAL")" = "$PIN" ]; then
  ln -s "$GLOBAL" "$VSG"; echo "VSG $PIN: $VSG -> $GLOBAL"; exit 0
fi
[ -e "$VSG" ] && die "$VSG exists but is not VSG $PIN — move it aside first"

W=$(mktemp -d /tmp/vsgbuild.XXXX)
cd "$W"
wget -q https://raw.githubusercontent.com/projectchrono/chrono/10.0.0/contrib/build-scripts/linux/buildVSG.sh
sed -i 's/^BUILDDEBUG=ON/BUILDDEBUG=OFF/' buildVSG.sh      # Release only; halves the time
say "building VSG $PIN in $W (Ninja Multi-Config)"
bash ./buildVSG.sh "$VSG"
[ "$(vsg_version "$VSG")" = "$PIN" ] || die "VSG install at $VSG is not $PIN"
rm -rf "$W"
say "VSG OK: $VSG"
