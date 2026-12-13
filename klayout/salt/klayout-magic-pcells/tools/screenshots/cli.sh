#!/bin/sh
# Print the command-line transcripts of guide.md, run in the pinned image
# with the repository where the guide puts it:
#
#   tools/screenshots/cli.sh > /tmp/cli.txt
#
# Each command is printed after "$ ", then its output. The cache lives in
# the container and starts empty, as on a fresh install.
set -eu
IMAGE="${KMP_IMAGE:-hpretl/iic-osic-tools@sha256:bc8a36ad88a3c9a8edf24cb4fa97141aaa570e1243be50b28eb90f980498e380}"
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
exec docker run --rm --user "$(id -u):$(id -g)" -e PDK=sky130A \
  -v "$REPO:/foss/designs/klayout-magic-pcells" -w /foss/designs/klayout-magic-pcells \
  "$IMAGE" --skip bash -lc /foss/designs/klayout-magic-pcells/tools/screenshots/cli_inside.sh 2>&1
