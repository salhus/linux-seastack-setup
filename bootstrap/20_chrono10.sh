#!/usr/bin/env bash
# Stage 20 — Chrono 10.0.0, PORTABLE (SEA-Stack Eigen ABI), into ~/project-chrono_v10/install.
#   source/                  projectchrono/chrono @ 10.0.0
#   chrono_ros_interfaces/   projectchrono/chrono_ros_interfaces (colcon, in place)
#   build_portable/ → install/
# Modules match the lab machine: HDF5, OpenMP, Parsers (URDF via ROS urdfdom), ROS, VSG.
. "$(dirname "$0")/common.sh"
CH=$HOME/project-chrono_v10
VSG=$HOME/Packages/vsg-chrono10
[ -f "$VSG/lib/cmake/vsg/vsgConfig.cmake" ] || die "run 10_vsg.sh first"
unset CXXFLAGS
# Pinned VSG first, so transitive find_dependency() calls never pick up the global (newer) SDK.
export CMAKE_PREFIX_PATH="$VSG${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
export LD_LIBRARY_PATH="$VSG/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

clone https://github.com/projectchrono/chrono "$CH/source" 10.0.0
clone https://github.com/projectchrono/chrono_ros_interfaces "$CH/chrono_ros_interfaces"

source_ros
say "chrono_ros_interfaces"
(cd "$CH/chrono_ros_interfaces" && colcon build)
set +u; . "$CH/chrono_ros_interfaces/install/setup.bash"; set -u

# A cache configured against the global VSG keeps stale *_DIR entries (assimp, draco, ...);
# drop it. Object files stay, so only VSG-dependent targets recompile.
if grep -qs "Packages/vsg/" "$CH/build_portable/CMakeCache.txt"; then
  say "build_portable was configured against ~/Packages/vsg — resetting CMake cache"
  rm -f "$CH/build_portable/CMakeCache.txt"
fi
say "configure Chrono (jobs=$JOBS)"
cmake -S "$CH/source" -B "$CH/build_portable" -G "Unix Makefiles" \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$CH/install" \
  -DCMAKE_CXX_FLAGS='-DEIGEN_MAX_ALIGN_BYTES=16 -DEIGEN_MAX_STATIC_ALIGN_BYTES=16' \
  -DCH_USE_SIMD=OFF \
  -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DBUILD_DEMOS=OFF \
  -DCH_ENABLE_HDF5=ON -DCH_ENABLE_OPENMP=ON \
  -DCH_ENABLE_MODULE_PARSERS=ON -DCH_ENABLE_MODULE_ROS=ON -DCH_ENABLE_MODULE_VSG=ON \
  -Dvsg_DIR="$VSG/lib/cmake/vsg" -DvsgImGui_DIR="$VSG/lib/cmake/vsgImGui" \
  -DvsgXchange_DIR="$VSG/lib/cmake/vsgXchange" -Dglslang_DIR="$VSG/lib/cmake/glslang"
say "build Chrono"
cmake --build "$CH/build_portable"
cmake --install "$CH/build_portable"

if grep -q "march=native" "$CH"/install/lib/cmake/Chrono/*.cmake; then
  die "Chrono install exports -march=native — SEA-Stack ABI will not match"
fi
say "Chrono v10 portable OK: $CH/install"
