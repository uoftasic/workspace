#!/usr/bin/env bash
# Runs inside the VS Code Dev Container once, when Dev Containers creates it
# (onCreateCommand in .devcontainer/devcontainer.json), before VS Code
# connects. A rebuild creates the container again, so it runs again then.
#
# It writes a print stylesheet for notebooks exported to HTML, in the
# designer user's home directory (see write_print_css). It needs no network.
#
# The script always ends with status 0, so the container starts.
set -u

say() { echo "[on-create $(date +%T)] $*"; }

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
