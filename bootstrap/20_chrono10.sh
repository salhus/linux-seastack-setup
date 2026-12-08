#!/usr/bin/env bash
# Stage 20 — Chrono 10.0.0, PORTABLE (SEA-Stack Eigen ABI), into ~/project-chrono_v10/install.
#   source/                  projectchrono/chrono @ 10.0.0
#   chrono_ros_interfaces/   projectchrono/chrono_ros_interfaces (colcon, in place)
#   build_portable/ → install/
# Modules match the lab machine: HDF5, OpenMP, Parsers (URDF via ROS urdfdom), ROS, VSG.
. "$(dirname "$0")/common.sh"
CH=$HOME/project-chrono_v10
VSG=$HOME/Packages/vsg
[ -f "$VSG/lib/cmake/vsg/vsgConfig.cmake" ] || die "run 10_vsg.sh first"
unset CXXFLAGS

clone https://github.com/projectchrono/chrono "$CH/source" 10.0.0
clone https://github.com/projectchrono/chrono_ros_interfaces "$CH/chrono_ros_interfaces"

source_ros
say "chrono_ros_interfaces"
(cd "$CH/chrono_ros_interfaces" && colcon build)
set +u; . "$CH/chrono_ros_interfaces/install/setup.bash"; set -u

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
