#!/usr/bin/env bash
# Stage 40 — ~/projects layout: clone every git repo, then build the Chrono consumers.
# Non-git lab folders (actuators-module, vgoswec_runs, reps, ros2_ws, upp,
# general_documents) are intentionally NOT recreated.
. "$(dirname "$0")/common.sh"
P=$HOME/projects
mkdir -p "$P"/{work/hil,training,tools,docs}

# path                                                       repo                                                      branch
REPOS="
work/cpp-vgoswec                                             salhus/cpp-vgoswec
work/cpp-vgwec-paper                                         salhus/cpp-vgwec-paper
work/hil/Marine_Robotics_HIL_Project_Chrono_ROS2-Controls    salhus/Marine_Robotics_HIL_Project_Chrono_ROS2-Controls
work/hil/Marine_Robotics_HIL_SEA-Stack                       salhus/Marine_Robotics_HIL_SEA-Stack
training/Training_Log_Marine_Robotics                        salhus/Training_Log_Marine_Robotics
tools/BEMRosetta                                             salhus/BEMRosetta
tools/dave                                                   cnicho35/dave                                             ros2
"
say "clone"
while read -r path repo branch; do
  [ -n "$path" ] || continue
  clone "https://github.com/$repo" "$P/$path" "$branch"
done <<< "$REPOS"
[ "${CLONE_ONLY:-0}" = 1 ] && exit 0

[ -f "$HOME/SEA-Stack/install/lib/cmake/SEAStack/SEAStackConfig.cmake" ] || die "run 30_seastack.sh first"
source_ros

say "cpp-vgoswec"
(
  source_env chrono10 seastack
  cd "$P/work/cpp-vgoswec"
  cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo -Wno-dev
  cmake --build build
  ctest --test-dir build --output-on-failure
)

for ws in Marine_Robotics_HIL_Project_Chrono_ROS2-Controls Marine_Robotics_HIL_SEA-Stack; do
  say "$ws"
  (
    if [ "$ws" = Marine_Robotics_HIL_SEA-Stack ]; then source_env chrono10 seastack; else source_env chrono10; fi
    cd "$P/work/hil/$ws"
    rosdep install --from-paths src -y --ignore-src
    colcon build --symlink-install
  )
done
say "projects OK"
