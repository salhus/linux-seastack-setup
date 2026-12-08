#!/usr/bin/env bash
# Stage 30 — SEA-Stack v1.2.0-local (= v1.2.0 + upstream 079d37e, the --no_gui hang fix)
# into ~/SEA-Stack/install, built against chrono10. Ends with the sphere-decay regression.
. "$(dirname "$0")/common.sh"
SS=$HOME/SEA-Stack
FIX=079d37e238408bd90e78289e1951964390dfba70
[ -f "$HOME/project-chrono_v10/install/lib/cmake/Chrono/ChronoConfig.cmake" ] || die "run 20_chrono10.sh first"

clone https://github.com/Project-SEA-Stack/SEA-Stack "$SS"
cd "$SS"
git fetch --tags origin
if git rev-parse -q --verify refs/heads/v1.2.0-local >/dev/null; then
  git checkout v1.2.0-local
else
  git checkout -b v1.2.0-local v1.2.0
  git cherry-pick "$FIX"
fi
git submodule update --init --recursive

[ -f build-config.json ] || cat > build-config.json <<JSON
{
    "ChronoDir": "$HOME/project-chrono_v10/install/lib/cmake/Chrono",
    "PythonRoot": "",
    "HDF5Dir": "",
    "Generator": ""
}
JSON

source_ros
source_env chrono10
unset CXXFLAGS
say "build SEA-Stack (jobs=$JOBS)"
./scripts/unix/build.sh --demos --vsg
cmake --install build --prefix "$SS/install"          # needs patchelf

say "regression: demo_sphere_decay (lab reference: final heave -1.998838)"
cd "$SS/build/bin/Release" 2>/dev/null || cd "$SS/build/bin"
./demo_sphere_decay --no_gui
tail -1 results/demos/sphere/decay.txt
