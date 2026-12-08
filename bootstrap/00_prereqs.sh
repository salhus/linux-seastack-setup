#!/usr/bin/env bash
# Stage 0 — apt packages, ROS 2 Jazzy, rosdep, gh login. Needs sudo. Re-runnable.
. "$(dirname "$0")/common.sh"
. /etc/os-release
[ "$VERSION_ID" = 24.04 ] || echo "WARN: written for Ubuntu 24.04; this is $VERSION_ID"

say "ROS 2 apt source"
sudo apt-get update
sudo apt-get install -y software-properties-common curl
sudo add-apt-repository -y universe
if ! dpkg -s ros2-apt-source >/dev/null 2>&1; then
  v=$(curl -s https://api.github.com/repos/ros-infrastructure/ros-apt-source/releases/latest \
      | grep -F tag_name | awk -F'"' '{print $4}')
  curl -L -o /tmp/ros2-apt-source.deb \
    "https://github.com/ros-infrastructure/ros-apt-source/releases/download/${v}/ros2-apt-source_${v}.${UBUNTU_CODENAME}_all.deb"
  sudo dpkg -i /tmp/ros2-apt-source.deb
  sudo apt-get update
fi

say "apt packages"
# liburdfdom-model4.0: SEA-Stack's install bundles run_seastack's deps by searching ldconfig;
# Chrono links ROS's urdfdom (/opt/ros, not in ldconfig), so a system copy must exist.
sudo apt-get install -y \
  build-essential cmake ninja-build git git-lfs wget unzip patchelf gh can-utils \
  libeigen3-dev libhdf5-dev libgtest-dev libx11-dev libxcb1-dev \
  libvulkan-dev vulkan-tools mesa-vulkan-drivers \
  liburdfdom-model4.0 \
  ros-jazzy-desktop ros-jazzy-ros2-control ros-jazzy-ros2-controllers \
  ros-jazzy-joint-state-broadcaster ros-jazzy-xacro \
  ros-jazzy-plotjuggler-ros ros-jazzy-rqt-reconfigure \
  python3-colcon-common-extensions python3-rosdep

say "rosdep"
[ -f /etc/ros/rosdep/sources.list.d/20-default.list ] || sudo rosdep init
rosdep update

say "GitHub CLI (needed for private repos in stage 40)"
gh auth status >/dev/null 2>&1 || gh auth login
gh auth setup-git

say "bashrc"
if grep -q "linux-seastack-setup bashrc" "$HOME/.bashrc"; then
  echo "  already present"
else
  cat "$(dirname "$0")/bashrc.snippet" >> "$HOME/.bashrc"
  echo "  appended bootstrap/bashrc.snippet — open a new terminal before stage 10"
fi
