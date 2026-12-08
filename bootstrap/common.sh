#!/usr/bin/env bash
# Shared by bootstrap/*.sh. Sourced, never executed.
set -euo pipefail

say()  { printf '\n== %s\n' "$*"; }
die()  { printf 'FAIL: %s\n' "$*" >&2; exit 1; }

# Parallel jobs: one per core, capped at one per 2 GB RAM (Chrono TUs are heavy).
if [ -z "${JOBS:-}" ]; then
  _mem_gb=$(awk '/MemTotal/ {print int($2/1048576)}' /proc/meminfo)
  JOBS=$(nproc)
  [ $((_mem_gb / 2)) -lt "$JOBS" ] && JOBS=$((_mem_gb / 2))
  [ "$JOBS" -ge 1 ] || JOBS=1
fi
export CMAKE_BUILD_PARALLEL_LEVEL=$JOBS

# ROS and the ~/env scripts are not `set -u` clean.
source_ros() { set +u; . /opt/ros/jazzy/setup.bash; set -u; }
source_env() { set +u; local f; for f in "$@"; do . "$HOME/env/$f.sh"; done; set -u; }

# clone URL DIR [BRANCH] — no-op if DIR is already a git checkout.
clone() {
  local url=$1 dir=$2 branch=${3:-}
  if [ -d "$dir/.git" ]; then echo "  exists: $dir"; return 0; fi
  mkdir -p "$(dirname "$dir")"
  git clone ${branch:+--branch "$branch"} "$url" "$dir"
}

[ -f "$HOME/env/_chrono_common.sh" ] || \
  die "clone this repo to ~/env first: git clone https://github.com/salhus/linux-seastack-setup ~/env"
