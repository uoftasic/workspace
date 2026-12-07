#!/usr/bin/env bash
# Runs inside the VS Code Dev Container once, when Dev Containers creates it
# (onCreateCommand in .devcontainer/devcontainer.json), before VS Code
# connects. A rebuild creates the container again, so it runs again then.
#
# It sets up two things for the notebooks, in the designer user's home
# directory:
#
#   - ipykernel 7.4.0, in ~/.local, which Python searches before the image's
#     site-packages. IIC-OSIC-TOOLS 2026.08 has ipykernel 7.3.0, which can
#     leave a request from VS Code unread: the kernel sits idle and a cell
#     stays running, most often during Run All in a notebook with ipympl
#     plots. ipykernel 7.4.0 fixes that (ipython/ipykernel#1529). The 2026.11
#     image already has 7.4.0, so there the install changes nothing; it stays
#     for anyone who sets the image back to 2026.08.
#     pip needs the network. If it fails, the script prints a warning, and
#     the notebooks use the image's ipykernel.
#
#   - A print stylesheet for notebooks exported to HTML (see
#     write_print_css). It needs no network.
#
# The script always ends with status 0, so the container starts.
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

# A notebook is made into a PDF by exporting it to HTML (Export -> HTML in
# the notebook toolbar's menu, which runs "jupyter nbconvert --to html") and
# printing that page from a browser. The image has no TeX, so the Jupyter
# extension's Export -> PDF fails with "xelatex not found on PATH".
#
# In nbconvert's HTML, a code line wider than its cell scrolls sideways, and
# a printed page cuts it off at the cell's right edge. nbconvert copies
# ~/.jupyter/custom/custom.css into every HTML file it writes; this one wraps
# those lines when the page is printed, and changes nothing on screen.
write_print_css() {
  mkdir -p "${HOME}/.jupyter/custom" && cat > "${HOME}/.jupyter/custom/custom.css" <<'EOF'
/* Written by the Dev Container's scripts/devcontainer/on_create.sh. In a
   notebook exported to HTML and printed, wrap code lines wider than the page
   instead of cutting them off. */
@media print {
  .jp-InputArea-editor, .highlight, .highlight pre, .jp-OutputArea-output pre {
    overflow: visible !important;
    white-space: pre-wrap !important;
    overflow-wrap: anywhere;
  }
}
EOF
}

if write_print_css; then
  say "notebooks exported to HTML print with long code lines wrapped"
else
  say "WARNING: could not write ~/.jupyter/custom/custom.css." \
    "A notebook exported to HTML prints with long code lines cut off."
fi
exit 0
