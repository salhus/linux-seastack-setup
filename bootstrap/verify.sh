#!/usr/bin/env bash
# Read-only health check. Run any time; prints PASS/FAIL/SKIP per item.
set -uo pipefail
pass() { printf '  PASS  %s\n' "$*"; }
fail() { printf '  FAIL  %s\n' "$*"; FAILS=$((FAILS+1)); }
skip() { printf '  SKIP  %s\n' "$*"; }
FAILS=0
CH=$HOME/project-chrono_v10/install
SS=$HOME/SEA-Stack

echo "== toolchain"
[ -f "$HOME/Packages/vsg/lib/cmake/vsg/vsgConfig.cmake" ] && pass "VSG global (~/Packages/vsg)" || skip "VSG global (~/Packages/vsg, only for chrono-main/dev)"
grep -qs 'PACKAGE_VERSION "1.1.11"' "$HOME/Packages/vsg-chrono10/lib/cmake/vsg/vsgConfigVersion.cmake" \
  && pass "VSG 1.1.11 for chrono10" || fail "VSG 1.1.11 (~/Packages/vsg-chrono10, stage 10)"
if [ -f "$CH/lib/cmake/Chrono/ChronoConfig.cmake" ]; then
  grep -q "march=native" "$CH"/lib/cmake/Chrono/*.cmake && fail "chrono10 exports -march=native" || pass "chrono10 portable"
else fail "chrono10 install"; fi
if [ -f "$SS/install/lib/cmake/SEAStack/SEAStackConfig.cmake" ]; then
  pass "SEA-Stack install ($(git -C "$SS" branch --show-current))"
  [ "$SS/install/lib/cmake/SEAStack/SEAStackConfig.cmake" -nt "$CH/lib/libChrono_core.so" ] \
    && pass "SEA-Stack newer than Chrono" || fail "SEA-Stack older than Chrono — rebuild cascade stale"
else fail "SEA-Stack install"; fi
for f in dev main; do
  d=$HOME/project-chrono$([ $f = dev ] && echo _sh)/build/cmake
  [ -f "$d/ChronoConfig.cmake" ] && pass "chrono-$f" || skip "chrono-$f (optional, stage 50)"
done

echo "== env switching"
for a in chrono10 chrono-dev chrono-main seastack; do
  grep -qs "alias $a=" "$HOME/.bashrc" && pass "alias $a" || fail "alias $a missing from ~/.bashrc"
done
out=$(bash -c 'set +u; . ~/env/chrono10.sh; . ~/env/seastack.sh; echo "F=$CHRONO_FLAVOR S=${SEAStack_DIR:-}"' 2>&1 | tail -1)
case $out in "F=v10 S=$SS/install"*) pass "chrono10 && seastack";; *) fail "chrono10 && seastack: $out";; esac
if [ -f "$CH/lib/libChrono_vsg.so" ]; then
  bash -c 'set +u; . ~/env/chrono10.sh >/dev/null 2>&1; ldd '"$CH"'/lib/libChrono_vsg.so' | grep -q "vsg-chrono10/lib/libvsg" \
    && pass "chrono10 loads VSG 1.1.11" || fail "chrono10 loads the wrong libvsg (check LD_LIBRARY_PATH)"
fi

echo "== projects"
P=$HOME/projects
for d in work/cpp-vgoswec work/cpp-vgwec-paper work/hil/Marine_Robotics_HIL_Project_Chrono_ROS2-Controls \
         work/hil/Marine_Robotics_HIL_SEA-Stack training/Training_Log_Marine_Robotics tools/BEMRosetta tools/dave; do
  [ -d "$P/$d/.git" ] && pass "$d" || fail "$d not cloned"
done
[ -x "$P/work/cpp-vgoswec/build/demo_vgoswec" ] && pass "cpp-vgoswec built" || fail "cpp-vgoswec not built"
for ws in Marine_Robotics_HIL_Project_Chrono_ROS2-Controls Marine_Robotics_HIL_SEA-Stack; do
  [ -f "$P/work/hil/$ws/install/setup.bash" ] && pass "$ws built" || fail "$ws not built"
done

echo; [ $FAILS -eq 0 ] && echo "ALL PASS" || echo "$FAILS FAIL(S)"
exit $FAILS
