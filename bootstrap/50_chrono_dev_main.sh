#!/usr/bin/env bash
# Stage 50 (optional) — the build-tree flavors behind `chrono-dev` and `chrono-main`.
#   dev  → ~/project-chrono_sh/{source,build}   salhus/chrono @ feature/actuators
#   main → ~/project-chrono/{source,build}      projectchrono/chrono @ main
# Native SIMD (default) — these are NOT SEA-Stack-compatible; that is what chrono10 is for.
# Usage: 50_chrono_dev_main.sh [dev|main|both]   (default: both)
. "$(dirname "$0")/common.sh"
WHICH=${1:-both}
VSG=$HOME/Packages/vsg      # global SDK (newest); chrono10 uses vsg-chrono10
unset CXXFLAGS
source_ros

build_flavor() {
  local root=$1 url=$2 branch=$3; shift 3
  clone "$url" "$root/source" "$branch"
  clone https://github.com/projectchrono/chrono_ros_interfaces "$root/chrono_ros_interfaces"
  (cd "$root/chrono_ros_interfaces" && colcon build)
  (
    set +u; . "$root/chrono_ros_interfaces/install/setup.bash"; set -u
    cmake -S "$root/source" -B "$root/build" -G "Unix Makefiles" -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_TESTING=OFF -DBUILD_DEMOS=ON \
      -DCH_ENABLE_MODULE_FEA=ON -DCH_ENABLE_MODULE_FEA_MULTIPHYSICS=ON \
      -DCH_ENABLE_MODULE_PARSERS=ON -DCH_ENABLE_MODULE_ROBOT_MODELS=ON \
      -DCH_ENABLE_MODULE_ROS=ON -DCH_ENABLE_MODULE_VSG=ON \
      -Dvsg_DIR="$VSG/lib/cmake/vsg" -DvsgImGui_DIR="$VSG/lib/cmake/vsgImGui" \
      -DvsgXchange_DIR="$VSG/lib/cmake/vsgXchange" -Dglslang_DIR="$VSG/lib/cmake/glslang" "$@"
    cmake --build "$root/build"
  )
  [ -f "$root/build/cmake/ChronoConfig.cmake" ] || die "no ChronoConfig.cmake in $root/build/cmake"
  say "OK: $root/build"
}

case $WHICH in dev|both)
  sudo apt-get install -y libirrlicht-dev
  say "chrono-dev (jobs=$JOBS)"
  build_flavor "$HOME/project-chrono_sh" https://github.com/salhus/chrono feature/actuators \
    -DCH_ENABLE_MODULE_IRRLICHT=ON ;;
esac
case $WHICH in main|both)
  say "chrono-main (jobs=$JOBS)"
  build_flavor "$HOME/project-chrono" https://github.com/projectchrono/chrono main ;;
esac
