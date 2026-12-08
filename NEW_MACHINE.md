# New machine setup

Rebuilds the lab workstation's toolchain, `~/projects` layout, and Chrono
switching on a fresh **Ubuntu 24.04** machine (written for the roaming laptop).
Every stage is re-runnable: finished steps are detected and skipped.

## What you get

```
~/env/                       this repo (git clone) — chrono10 / chrono-dev / chrono-main / seastack
~/Packages/vsg/              VSG SDK, newest (global in ~/.bashrc) → chrono-main / chrono-dev
~/Packages/vsg-chrono10/     VSG 1.1.11 pinned for Chrono 10 → chrono10 (symlink to vsg/ if that is 1.1.11)
~/project-chrono_v10/        Chrono 10.0.0, portable  → chrono10   (SEA-Stack ABI)
  source/ chrono_ros_interfaces/ build_portable/ install/
~/SEA-Stack/                 v1.2.0-local (v1.2.0 + 079d37e)  → seastack
~/project-chrono_sh/         salhus/chrono@feature/actuators, build tree → chrono-dev   (optional)
~/project-chrono/            projectchrono/chrono@main, build tree        → chrono-main  (optional)
~/projects/
├── work/
│   ├── cpp-vgoswec/
│   ├── cpp-vgwec-paper/
│   └── hil/
│       ├── Marine_Robotics_HIL_Project_Chrono_ROS2-Controls/
│       └── Marine_Robotics_HIL_SEA-Stack/
├── training/
│   └── Training_Log_Marine_Robotics/
├── tools/
│   ├── BEMRosetta/
│   └── dave/                (cnicho35/dave@ros2 — cloned, not built)
└── docs/
```

**Git repos only.** The lab's non-git folders (`work/actuators-module`,
`work/vgoswec_runs`, `training/reps`, `training/ros2_ws`, `tools/upp`,
`docs/general_documents`) are deliberately not recreated.

## Steps

```bash
sudo apt install -y git
git clone https://github.com/salhus/linux-seastack-setup ~/env
~/env/bootstrap/00_prereqs.sh        # apt + ROS 2 Jazzy + rosdep + gh login + ~/.bashrc block
```

**Open a new terminal** (picks up ROS, VSG paths, and the aliases), then:

```bash
~/env/bootstrap/10_vsg.sh            # VSG 1.1.11 → ~/Packages/vsg-chrono10
~/env/bootstrap/20_chrono10.sh       # Chrono 10 portable → ~/project-chrono_v10/install
~/env/bootstrap/30_seastack.sh       # SEA-Stack v1.2.0-local → ~/SEA-Stack/install (+ regression)
~/env/bootstrap/40_projects.sh       # clone ~/projects, build cpp-vgoswec + both HIL workspaces
~/env/bootstrap/50_chrono_dev_main.sh  # optional: chrono-dev and chrono-main (arg: dev|main|both)
~/env/bootstrap/verify.sh            # PASS/FAIL checklist
```

Run them in order; each checks that the previous stage finished. Parallel jobs
default to one per core, capped at one per 2 GB RAM — override with `JOBS=4`.
To only clone the projects (no builds): `CLONE_ONLY=1 ~/env/bootstrap/40_projects.sh`.

| Stage | What it pins | Pass signal |
|-------|--------------|-------------|
| 10 | VSG 1.1.11 via Chrono 10's `buildVSG.sh` (Release only) into `~/Packages/vsg-chrono10`; symlinked if `~/Packages/vsg` is already 1.1.11 | `vsg-chrono10/.../vsgConfigVersion.cmake` = 1.1.11 |
| 20 | Chrono `10.0.0`, `CH_USE_SIMD=OFF`, `EIGEN_MAX_ALIGN_BYTES=16`; HDF5, OpenMP, Parsers, ROS, VSG | "Chrono v10 portable OK" (fails if `-march=native` leaks) |
| 30 | SEA-Stack `v1.2.0` + `079d37e`, `--demos --vsg` | sphere decay final heave **−1.998838** (lab reference) |
| 40 | `~/projects` clones; `cpp-vgoswec` (RelWithDebInfo) + `ctest`; both HIL `colcon build --symlink-install` | `100% tests passed`; colcon `Summary: 5 packages finished` ×2 |
| 50 | dev/main build trees, native SIMD, + FEA, Robot models (dev also Irrlicht) | `OK: …/build` |

## After setup — daily workflow

Identical on both machines:

```bash
chrono10 && seastack                       # cpp-vgoswec, HIL SEA-Stack, SEA-Stack demos
chrono10                                   # original HIL workspace
chrono-dev  /  chrono-main                 # Chrono-only work; clears SEA-Stack
```

| Project | Shell setup | Build |
|---------|-------------|-------|
| `work/cpp-vgoswec` | `chrono10 && seastack` | `cmake -S . -B build -DCMAKE_BUILD_TYPE=RelWithDebInfo -Wno-dev && cmake --build build && ctest --test-dir build` |
| `work/hil/Marine_Robotics_HIL_SEA-Stack` | `chrono10 && seastack` | `colcon build --symlink-install` |
| `work/hil/Marine_Robotics_HIL_Project_Chrono_ROS2-Controls` | `chrono10` | `colcon build --symlink-install` |

Use a fresh terminal per colcon workspace. Keeping the machines in sync is just
`git pull` in each repo (including `~/env`); rebuild per the
[rebuild cascade](README.md#rebuild-cascade) when Chrono or SEA-Stack moves.

## Known gotchas (all handled by the scripts)

- **`patchelf`** is required by SEA-Stack v1.2.0's `cmake --install` (it bundles
  Chrono/VSG `.so` copies into `~/SEA-Stack/install/lib`). Rebuild Chrono ⇒
  re-run stage 30.
- **`build-config.json`** (git-ignored) must point SEA-Stack at
  `~/project-chrono_v10/install/lib/cmake/Chrono`; stage 30 writes it.
- **ROS must be sourced when building Chrono** so the ROS module and URDF
  (urdfdom from `/opt/ros/jazzy`) are found. Consumers then need
  `find_package(Chrono COMPONENTS Parsers)` *before* `find_package(SEAStack)` —
  already done in `cpp-vgoswec`.
- **`v1.2.0-local` is not on GitHub.** It is re-created locally by
  cherry-picking upstream `079d37e` (fixes `--no_gui` demos spinning forever).
- **`gh auth login`** is needed once: `cpp-vgwec-paper` and
  `Training_Log_Marine_Robotics` are private.

## Bringing an existing machine in line

On the lab machine `~/env` was a plain copy. Swap it for a clone so both
machines track the same scripts:

```bash
mv ~/env ~/env.copy && git clone https://github.com/salhus/linux-seastack-setup ~/env
diff -r -x .git -x bootstrap -x '*.md' -x '*.native_bak' ~/env.copy ~/env && rm -rf ~/env.copy
```

The copy is only deleted if `diff` finds no differences.
