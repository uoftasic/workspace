#!/usr/bin/env bash
# Enable VNC clipboard sync inside a running IIC-OSIC-TOOLS container.
# TigerVNC needs vncconfig; Xfce often needs autocutsel for PRIMARY/CLIPBOARD.
set -euo pipefail

CONTAINER_NAME="${CONTAINER_NAME:-asic-edu-osic}"
# docker (default) or container (Apple's runtime; see start_vnc_apple.sh). Both take
# the same exec/cp arguments.
CTR="${CONTAINER_CLI:-docker}"
DISPLAY_NUM="${VNC_DISPLAY:-:1}"

# Run on the host, this script reaches the container with "$CTR exec". The VS
# Code Dev Container runs it inside the container instead
# (scripts/devcontainer/post_start.sh), where there is no docker to call. With
# CONTAINER_CLI unset and the image's /foss/pdks present, it runs the commands
# directly.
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

# ctr_exec_root CMD...: run CMD as root in the container. Inside the container
# this needs sudo without a password. The designer user of
# hpretl/iic-osic-tools-devcontainer:2026.08 doesn't have that, so there the
# function skips CMD and returns 1. On 2026.11 the designer user has it, so
# CMD runs.
ctr_exec_root() {
  if [ "${IN_CONTAINER}" = 1 ]; then
    sudo -n true 2>/dev/null || return 1
    sudo -n "$@"
  else
    "${CTR}" exec -u root "${CONTAINER_NAME}" "$@"
  fi
}

if ! ctr_exec true 2>/dev/null; then
  echo "WARNING: container ${CONTAINER_NAME} not running — skip VNC desktop setup."
  exit 0
fi

if ! ctr_exec bash -lc "command -v autocutsel >/dev/null 2>&1"; then
  ctr_exec_root bash -lc \
    "DEBIAN_FRONTEND=noninteractive apt-get update -qq \
     && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq autocutsel" \
    2>/dev/null || true
fi

ctr_exec bash -lc "
set -e
export DISPLAY='${DISPLAY_NUM}'

# The patterns are anchored with ^ on purpose. pgrep -f matches whole command
# lines, and this script's own bash -lc command line contains every helper's
# name, so an unanchored pattern always matches it and no helper ever starts.
start_if_missing() {
  local pattern=\$1
  shift
  if pgrep -f \"\$pattern\" >/dev/null 2>&1; then
    return 0
  fi
  \"\$@\" >/dev/null 2>&1 &
}

if command -v vncconfig >/dev/null 2>&1; then
  start_if_missing '^vncconfig ' vncconfig -iconic -display '${DISPLAY_NUM}'
fi

if command -v autocutsel >/dev/null 2>&1; then
  start_if_missing '^autocutsel -fork\$' autocutsel -fork
  start_if_missing '^autocutsel -fork -s PRIMARY' autocutsel -fork -s PRIMARY
fi
" 2>/dev/null || echo "WARNING: VNC clipboard helpers could not be started."
