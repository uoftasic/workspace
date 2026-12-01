#!/usr/bin/env bash
# Dress the workbench desktop: our wallpaper, and launchers for the tools a
# student actually opens.
#
# The stock first-launch desktop is a Johannes Kepler University wallpaper,
# cropped at 1280x800, with NO desktop icons at all — nothing to click and no
# indication of what to do next. This fixes that.
#
# Run on the HOST, against a running container:
#   ./install_desktop.sh                      # defaults to asic-edu-osic
#   CONTAINER_NAME=my-box ./install_desktop.sh
#
# The VS Code Dev Container runs it inside the container instead, from
# scripts/devcontainer/post_start.sh. There, with CONTAINER_CLI unset, it runs
# the commands directly rather than through docker exec and docker cp.
#
# Idempotent. Safe to call from post_start_services.sh on every launch.
set -euo pipefail

CONTAINER_NAME="${CONTAINER_NAME:-asic-edu-osic}"
# docker (default) or container (Apple's runtime; see start_vnc_apple.sh). Both take
# the same exec/cp arguments.
CTR="${CONTAINER_CLI:-docker}"
DISPLAY_NUM="${VNC_DISPLAY:-:1}"
HERE="$(cd "$(dirname "$0")" && pwd)"
WALLPAPER="${HERE}/asic-edu-wallpaper.png"

# Inside the container: CONTAINER_CLI unset and the image's /foss/pdks present.
IN_CONTAINER=0
if [ -z "${CONTAINER_CLI:-}" ] && [ -d /foss/pdks ]; then
  IN_CONTAINER=1
fi

# ctr_exec CMD...: run CMD in the container.
ctr_exec() {
  if [ "${IN_CONTAINER}" = 1 ]; then
    "$@"
  else
    "${CTR}" exec "${CONTAINER_NAME}" "$@"
  fi
}

# ctr_cp SRC DST: copy SRC to DST in the container.
ctr_cp() {
  if [ "${IN_CONTAINER}" = 1 ]; then
    cp "$1" "$2"
  else
    "${CTR}" cp "$1" "${CONTAINER_NAME}:$2"
  fi
}

if ! ctr_exec true 2>/dev/null; then
  echo "WARNING: container ${CONTAINER_NAME} not running — skipping desktop setup."
  exit 0
fi

[ -f "${WALLPAPER}" ] || { echo "WARNING: ${WALLPAPER} missing — skipping."; exit 0; }

ctr_cp "${WALLPAPER}" /tmp/asic-edu-wallpaper.png

ctr_exec bash -c '
set -e
export DISPLAY="'"${DISPLAY_NUM}"'"
mkdir -p "$HOME/.local/share/asic-edu" "$HOME/Desktop"
cp /tmp/asic-edu-wallpaper.png "$HOME/.local/share/asic-edu/wallpaper.png"

# gio (the trust mark on each launcher) and xfconf (the wallpaper) reach the
# desktop session over D-Bus. docker exec, and the post-start step of the Dev
# Container, do not inherit its address, so borrow it from the running
# xfce4-session. Without it, gio set fails with "Setting attribute
# metadata::xfce-exe-checksum not supported", and a double-click on a launcher
# opens an "Untrusted application launcher" dialog instead of the tool.
# (No apostrophes in this script: it is one single-quoted bash -c argument.)
bus="$(grep -z DBUS_SESSION_BUS_ADDRESS /proc/$(pgrep -f xfce4-session | head -1)/environ 2>/dev/null | tr -d "\0" | cut -d= -f2-)"
[ -n "$bus" ] && export DBUS_SESSION_BUS_ADDRESS="$bus"

# --- launchers ------------------------------------------------------------
# Xfce only trusts a .desktop file it considers executable, and only shows one
# on the desktop if it is marked trusted. Both lines below matter.
mk() {   # mk <file> <Name> <Comment> <Exec> <Icon> <Terminal>
  cat > "$HOME/Desktop/$1" <<DESKTOP
[Desktop Entry]
Version=1.0
Type=Application
Name=$2
Comment=$3
Exec=$4
Icon=$5
Terminal=$6
Categories=Development;
DESKTOP
  chmod +x "$HOME/Desktop/$1"
  gio set "$HOME/Desktop/$1" metadata::xfce-exe-checksum \
      "$(sha256sum "$HOME/Desktop/$1" | awk "{print \$1}")" 2>/dev/null || true
}

mk terminal.desktop  "Terminal"      "Where every course command is typed" \
   "xfce4-terminal --working-directory=/foss/designs" "utilities-terminal" false
mk courses.desktop   "My courses"    "List the course modules you have added" \
   "xfce4-terminal --working-directory=/foss/designs --hold --command=\"bash -lc \\\". /foss/designs/common/.designinit; mod\\\"\"" "folder-documents" false
mk xschem.desktop    "XSchem"        "Draw and simulate schematics (analog track)" \
   "bash -lc \". /foss/designs/common/.designinit >/dev/null 2>&1; exec xschem\"" "applications-electronics" false
mk magic.desktop     "Magic"         "Draw and inspect layout (analog track)" \
   "bash -lc \". /foss/designs/common/.designinit >/dev/null 2>&1; exec magic -d X11 -T sky130A\"" "applications-electronics" false
# KLayout starts in edit mode (-e), and klayout_sky130A.py makes File > Open
# apply the sky130A technology. Without it a GDS opened from the File menu
# shows bare layer numbers; the script says why.
mk klayout.desktop   "KLayout"       "Open a GDSII and look at your chip" \
   "bash -lc \". /foss/designs/common/.designinit >/dev/null 2>&1; exec klayout -e -rm /foss/designs/scripts/klayout_sky130A.py\"" "image-x-generic" false
mk surfer.desktop    "Surfer"        "Open a waveform (.vcd / .fst)" \
   "bash -lc \"exec surfer\"" "utilities-system-monitor" false
mk docs.desktop      "Course manuals" "edu.uoftasic.com" \
   "xdg-open https://edu.uoftasic.com/" "text-html" false

# --- wallpaper ------------------------------------------------------------
# Uses the session bus borrowed above; without one, xfconf-query starts a
# fresh bus of its own.
set_wallpaper() {
  for prop in $(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E "last-image$"); do
    xfconf-query -c xfce4-desktop -p "$prop" -s "$HOME/.local/share/asic-edu/wallpaper.png" 2>/dev/null || true
  done
  for prop in $(xfconf-query -c xfce4-desktop -l 2>/dev/null | grep -E "image-style$"); do
    xfconf-query -c xfce4-desktop -p "$prop" -s 5 2>/dev/null || true   # 5 = zoomed
  done
}
set_wallpaper || true

# Make sure the desktop actually shows icons, then repaint.
xfconf-query -c xfce4-desktop -p /desktop-icons/style -s 2 2>/dev/null || true

# Repaint. NEVER pkill xfdesktop here: it does not come back on its own, and you
# are left with a black screen and no icons, which is worse than the wallpaper we
# were trying to replace. --reload is a no-op if it is not running, so start it.
if pgrep -x xfdesktop >/dev/null 2>&1; then
  xfdesktop --reload 2>/dev/null || true
else
  (setsid xfdesktop >/dev/null 2>&1 &) || true
fi
sleep 2
pgrep -x xfdesktop >/dev/null 2>&1 || echo "WARNING: xfdesktop is not running — desktop will be blank."
echo "desktop configured: $(ls "$HOME/Desktop" | wc -l) launchers, xfdesktop pid $(pgrep -x xfdesktop | head -1)"
'
