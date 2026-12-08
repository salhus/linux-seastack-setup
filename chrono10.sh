#!/usr/bin/env bash
# Chrono v10 — install tree. The SEA-Stack-compatible flavor.
#
# Source, do not execute:  chrono10
# Pair with SEA-Stack:     chrono10 && seastack

if [ -z "${_CHRONO_COMMON_LOADED:-}" ]; then
  . "$HOME/env/_chrono_common.sh" || return 1
  _CHRONO_COMMON_LOADED=1
fi

_chrono_reset

export CHRONO_ROOT=$HOME/project-chrono_v10/install
export CHRONO_PREFIX=$CHRONO_ROOT          # back-compat alias
export CHRONO_FLAVOR=v10
export Chrono_DIR=$CHRONO_ROOT/lib/cmake/Chrono
export CHRONO_DATA_DIR=$CHRONO_ROOT/share/chrono/data/

# VSG resolves assets as "vsg/fonts/..." relative to this root, so it must be
# the data dir itself, not data/vsg. One level too deep => font lookup fails
# and the renderer segfaults on frame 1.
export VSG_FILE_PATH=${CHRONO_DATA_DIR%/}

# Chrono v10 is built portable (CH_USE_SIMD=OFF, EIGEN_MAX_ALIGN_BYTES=16)
# to match SEAStack::Core. Do NOT add -march=native (see SEA-Stack BUILD_CHRONO.md).

# Chrono 10 needs VSG 1.1.11 (bootstrap/10_vsg.sh); it must win over the global ~/Packages/vsg.
_env_prepend CMAKE_PREFIX_PATH "$HOME/Packages/vsg-chrono10"
_env_prepend LD_LIBRARY_PATH   "$HOME/Packages/vsg-chrono10/lib"
_env_prepend CMAKE_PREFIX_PATH "$CHRONO_ROOT"
_env_prepend LD_LIBRARY_PATH   "$CHRONO_ROOT/lib"

_chrono_report
