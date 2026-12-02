#!/usr/bin/env bash
# Runs inside the VS Code Dev Container once, when Dev Containers creates it
# (onCreateCommand in .devcontainer/devcontainer.json), before VS Code
# connects. A rebuild creates the container again, so it runs again then.
#
# Installs ipykernel 7.4.0 for the notebooks, in the designer user's own
# site-packages (~/.local), which Python searches before the image's. The
# image, IIC-OSIC-TOOLS 2026.08, has ipykernel 7.3.0, which can leave a
# request from VS Code unread: the kernel sits idle and a cell stays running,
# most often during Run All in a notebook with ipympl plots. ipykernel 7.4.0
# fixes that (ipython/ipykernel#1529).
#
# pip needs the network. If it fails, the script prints a warning and still
# ends with status 0, so the container starts and the notebooks use the
# image's ipykernel.
set -u

IPYKERNEL_VERSION=7.4.0

say() { echo "[on-create $(date +%T)] $*"; }
ipykernel_version() { python3 -c 'import ipykernel; print(ipykernel.__version__)' 2>/dev/null || echo "none"; }

say "installing ipykernel ${IPYKERNEL_VERSION} for the notebooks"
if python3 -m pip install --user --break-system-packages --quiet --no-input \
    --disable-pip-version-check --no-warn-script-location \
    --timeout 10 --retries 1 "ipykernel==${IPYKERNEL_VERSION}"; then
  say "notebooks use ipykernel $(ipykernel_version)"
else
  say "WARNING: could not install ipykernel ${IPYKERNEL_VERSION} (pip failed; is the network up?)." \
    "Notebooks use the image's ipykernel $(ipykernel_version), which can leave a cell running." \
    "Once the network is up, run: bash /foss/designs/scripts/devcontainer/on_create.sh"
fi
exit 0
