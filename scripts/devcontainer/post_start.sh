#!/usr/bin/env bash
# Runs inside the VS Code Dev Container each time it starts (postStartCommand
# in .devcontainer/devcontainer.json). It does inside the container what
# scripts/post_start_services.sh does from the host after scripts/start_vnc.sh
# starts the container:
#   - converts Windows (CRLF) line endings in the workspace's shell scripts and
#     EDA config files to LF
#   - starts the VNC clipboard helpers and sets SendPrimary=0, so selecting
#     text on the desktop doesn't replace the clipboard of your computer
#   - puts the UofT ASIC wallpaper and the tool launchers on the desktop
# It also creates ~/.hushlogin, and writes /tmp/asic-edu-post-start.done when
# it has finished. A step that fails prints a warning; the script still ends
# with status 0, so VS Code doesn't report the container as broken over a
# missing wallpaper.
set -u

DESIGNS=/foss/designs
DONE_FILE=/tmp/asic-edu-post-start.done
DISPLAY_NUM=:1
rm -f "${DONE_FILE}"

say() { echo "[post-start $(date +%T)] $*"; }

# Run a workspace script through tr, so it still runs if a Windows editor gave
# it CRLF line endings. CONTAINER_CLI stays unset: that tells the desktop
# scripts they are inside the container.
run_script() {
  local script=$1
  shift
  bash <(tr -d '\r' < "${DESIGNS}/${script}") "$@"
}

# First the line endings: terminals source common/.designinit, and they may
# open before the desktop is up.
run_script scripts/fix_line_endings.sh "${DESIGNS}" || say "WARNING: fix_line_endings.sh failed"

# Ubuntu's /etc/bash.bashrc prints a "To run a command as administrator" hint
# in every terminal for members of the sudo group, which the image's designer
# user is, until this file exists.
touch "${HOME}/.hushlogin"

# The image's entrypoint starts the desktop in the background, so it may not
# be up yet. Wait for the X server on :1 and for xfdesktop, which draws the
# wallpaper and icons. install_desktop.sh starts an xfdesktop of its own if
# none is running, so running it too early would leave two.
for _ in $(seq 1 120); do
  if xdpyinfo -display "${DISPLAY_NUM}" >/dev/null 2>&1 && pgrep -x xfdesktop >/dev/null 2>&1; then
    break
  fi
  sleep 1
done
if ! xdpyinfo -display "${DISPLAY_NUM}" >/dev/null 2>&1; then
  say "WARNING: the desktop (X display ${DISPLAY_NUM}) did not start within 120 s; skipping desktop setup."
  exit 0
fi
pgrep -x xfdesktop >/dev/null 2>&1 || say "WARNING: xfdesktop is not running yet; install_desktop.sh will start it."
say "desktop is up on ${DISPLAY_NUM}"

run_script scripts/configure_vnc_desktop.sh || say "WARNING: configure_vnc_desktop.sh failed"
# TigerVNC sends the desktop's selection (PRIMARY) to your computer's
# clipboard unless SendPrimary is 0.
vncconfig -display "${DISPLAY_NUM}" -set SendPrimary=0 || say "WARNING: could not set SendPrimary=0"

# install_desktop.sh finds its wallpaper next to itself, so run it by path
# (it was just converted to LF above).
bash "${DESIGNS}/scripts/desktop/install_desktop.sh" || say "WARNING: install_desktop.sh failed"

date -Is > "${DONE_FILE}"
say "done"
