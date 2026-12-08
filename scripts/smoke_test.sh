#!/usr/bin/env bash
# First-run check: tools, a PDK, and course-module helpers. Run inside the container.
#
#   scripts/smoke_test.sh          checks sky130A, the PDK the courses use
#   scripts/smoke_test.sh asap7    checks another PDK in /foss/pdks
set -euo pipefail

SMOKE_PDK="${1:-sky130A}"
case "${SMOKE_PDK}" in
  [!A-Za-z0-9]* | *[!A-Za-z0-9._-]*)
    echo "Usage: $0 [PDK]   (a folder in ${PDK_ROOT:-/foss/pdks}; default sky130A)" >&2
    exit 2 ;;
esac

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)/.."
REPO_ROOT="$(cd "${REPO_ROOT}" && pwd)"
# Prefer the real mount path in-container; fall back to this checkout on the host.
export DESIGNS="${DESIGNS:-${REPO_ROOT}}"

# Remember what the CALLER's shell had before we touch anything. This script
# sources the environment itself so it can run from anywhere, which means that
# by the time it checks the PDK it has already fixed it — so on its own it can
# never tell you that your own terminal is misconfigured. That is the failure
# students actually hit: the smoke test passes, then XSchem opens on the wrong
# PDK in the very next command, because their shell never sourced anything.
INHERITED_PDK="${PDK:-unset}"
# The same for KLayout. A KLayout started from the caller's terminal loads the
# klayout-magic-pcells plugin only if that terminal's KLAYOUT_PATH includes
# $DESIGNS/klayout, and it gets .designinit's KMP_PDKS and KMP_DRC_MODE only if
# that terminal has them set.
INHERITED_KLAYOUT_PATH="${KLAYOUT_PATH:-}"
INHERITED_KMP_PDKS="${KMP_PDKS:-unset}"
INHERITED_KMP_DRC_MODE="${KMP_DRC_MODE:-unset}"
INHERITED_ASIC_EDU_PDK="${ASIC_EDU_PDK:-}"

# The checks below are for SMOKE_PDK: sky130A, the PDK the courses use, unless
# the first argument names another. ASIC_EDU_PDK picks the PDK that
# .designinit loads, and a terminal that the VS Code extension opened for
# another PDK has it set, so set it here. The caller's shell keeps its own
# value.
export ASIC_EDU_PDK="${SMOKE_PDK}"

# shellcheck source=/dev/null
[ -f "${REPO_ROOT}/common/.designinit" ] && . "${REPO_ROOT}/common/.designinit"

fail=0
check() {
  if command -v "$1" >/dev/null 2>&1; then
    echo "OK  $1"
  else
    echo "FAIL  $1 not found"
    fail=1
  fi
}

echo "=== ASIC-EDU workspace smoke test ==="
check ngspice
# ngspice's banner opens with a row of asterisks and puts the version on the
# SECOND line, so "head -1" printed a bare ****** - which, in the first command
# a student ever runs, reads like something went wrong.
if ngspice -v >/dev/null 2>&1; then
  ver=$(ngspice -v 2>/dev/null | grep -m1 -oE 'ngspice-[0-9][0-9.]*' || true)
  echo "    ${ver:-ngspice (version not reported)}"
fi
check xschem
check magic
check netgen
check yosys
check klayout

# Check the PDK the tools are actually USING, not just that a directory exists.
#
# sky130A always exists in this image, so "is the directory there" passes even
# when the environment is pointed at a different PDK entirely. The image starts
# on ihp-sg13g2, and PDKPATH, SPICE_USERINIT_DIR and KLAYOUT_PATH follow that,
# not $PDK — so ngspice and KLayout can be reading IHP setup while this script
# cheerfully reports sky130A. That is a false pass in the one check that is
# supposed to gate the whole workbench.
if [ ! -d "${PDK_ROOT:-/foss/pdks}/${SMOKE_PDK}" ]; then
  echo "FAIL  ${SMOKE_PDK} not present at ${PDK_ROOT:-/foss/pdks}/${SMOKE_PDK}"
  fail=1
elif [ "${PDK:-}" != "${SMOKE_PDK}" ]; then
  echo "FAIL  PDK is '${PDK:-unset}', not ${SMOKE_PDK} — run: . ${DESIGNS:-/foss/designs}/.designinit"
  fail=1
elif [ "${PDKPATH:-}" != "${PDK_ROOT:-/foss/pdks}/${SMOKE_PDK}" ]; then
  # This is the failure mode that used to slip through: $PDK says sky130A while
  # the derived paths still point at whichever PDK the image booted on.
  echo "FAIL  PDKPATH is '${PDKPATH:-unset}', not ${PDK_ROOT:-/foss/pdks}/${SMOKE_PDK}"
  echo "      run: . ${DESIGNS:-/foss/designs}/.designinit"
  fail=1
else
  echo "OK  PDK ${SMOKE_PDK} at ${PDKPATH}"
  # ics55 has no SPICE models, and the image's switcher unsets
  # SPICE_USERINIT_DIR for it.
  for v in SPICE_USERINIT_DIR KLAYOUT_PATH; do
    case "${!v:-}" in
      *"${SMOKE_PDK}"*) : ;;
      "") if [ "${v}" = KLAYOUT_PATH ] || [ -d "${PDKPATH}/libs.tech/ngspice" ]; then
            echo "WARN  ${v} is unset"
          fi ;;
      *)  echo "WARN  ${v} does not mention ${SMOKE_PDK}: ${!v}" ;;
    esac
  done
  if [ -n "${STD_CELL_LIBRARY:-}" ] && [ -d "${PDKPATH}/libs.ref/${STD_CELL_LIBRARY}" ]; then
    echo "OK  standard cells ${STD_CELL_LIBRARY}"
  else
    echo "FAIL  STD_CELL_LIBRARY is '${STD_CELL_LIBRARY:-unset}', which is not a folder in ${PDKPATH}/libs.ref"
    fail=1
  fi
  # What the PDK has for each tool. asap7 and ics55, new in the 2026.11 image,
  # have no Magic or netgen setup, and ics55 has no SPICE models at all. An
  # INFO line is a fact about the PDK, not a fault in the workspace.
  if [ -d "${PDKPATH}/libs.tech/ngspice" ]; then
    echo "OK  ngspice models of ${SMOKE_PDK}"
  else
    echo "INFO  ${SMOKE_PDK} has no SPICE models, so there is nothing to simulate with ngspice"
  fi
  if [ -f "${PDKPATH}/libs.tech/xschem/xschemrc" ]; then
    echo "OK  XSchem symbols of ${SMOKE_PDK}"
  else
    echo "INFO  ${SMOKE_PDK} has no XSchem symbols"
  fi
  if [ -f "${PDKPATH}/libs.tech/magic/${SMOKE_PDK}.magicrc" ]; then
    echo "OK  Magic technology ${SMOKE_PDK}"
  else
    echo "INFO  ${SMOKE_PDK} has no Magic technology; use KLayout for its layout, DRC and LVS"
  fi
  if [ -d "${PDKPATH}/libs.tech/netgen" ]; then
    echo "OK  netgen setup of ${SMOKE_PDK}"
  else
    echo "INFO  ${SMOKE_PDK} has no netgen setup"
  fi
  # Now report on the shell that called us, which we deliberately snapshotted
  # before sourcing anything.
  if [ "${SMOKE_PDK}" != "sky130A" ]; then
    if [ "${INHERITED_PDK}" != "${SMOKE_PDK}" ]; then
      echo "INFO  your shell is on PDK '${INHERITED_PDK}'. To put it on ${SMOKE_PDK}, run:"
      echo "        export ASIC_EDU_PDK=${SMOKE_PDK}; . ${DESIGNS}/.designinit"
    fi
  elif [ "${INHERITED_PDK}" != "sky130A" ] && [ -n "${INHERITED_ASIC_EDU_PDK}" ] &&
     [ "${INHERITED_ASIC_EDU_PDK}" != "sky130A" ]; then
    echo "WARN  your shell is on PDK '${INHERITED_PDK}' and has ASIC_EDU_PDK='${INHERITED_ASIC_EDU_PDK}'."
    echo "      The VS Code extension sets ASIC_EDU_PDK to the PDK picked in its PDK"
    echo "      switcher, in each terminal it opens. The checks above ran on sky130A,"
    echo "      the PDK the courses use. To put this terminal on sky130A, run:"
    echo "        unset ASIC_EDU_PDK; . ${DESIGNS}/.designinit"
  elif [ "${INHERITED_PDK}" != "sky130A" ]; then
    echo "WARN  your shell started on PDK '${INHERITED_PDK}', not sky130A."
    echo "      This script fixed its own environment, so the checks above pass,"
    echo "      but tools you launch from that terminal will use the wrong PDK."
    echo "      Every login shell should pick this up automatically from"
    echo "      ${DESIGNS}/.designinit — if it is not, open a new terminal, or run:"
    echo "        . ${DESIGNS}/.designinit"
  fi
fi

# KLayout. A hidden KLayout runs scripts/klayout_check.py, which prints the
# technologies and libraries KLayout loaded and the entries of the Magic menu.
# The technology to look for is the one the PDK's .lyt file names (sg13g2 for
# ihp-sg13g2, gf180mcu for gf180mcuD).
#
# For the four PDKs that klayout-magic-pcells supports, common/.designinit puts
# the plugin on KLAYOUT_PATH. The script then builds one NMOS PCell from the
# plugin's library, and the plugin's own doctor starts Magic for the PDK and
# checks the running Magic against the device list the plugin ships. The two
# take 5 to 10 s, most of it KLayout starting. .designinit leaves the plugin
# out for any other PDK, such as asap7 and ics55, which have no Magic
# technology, so for those there is nothing more to check.
echo "--- KLayout ---"
plugin_dir="${REPO_ROOT}/klayout/salt/klayout-magic-pcells"
plugin_tag="$(awk '$1 == "tag" { print $2 }' "${REPO_ROOT}/klayout/PLUGIN_VERSION" 2>/dev/null || true)"
kl_tech="$(sed -n 's:.*<name>\(.*\)</name>.*:\1:p' "${PDKPATH:-}"/libs.tech/klayout/tech/*.lyt 2>/dev/null | head -1 || true)"
case "${SMOKE_PDK}" in
  sky130A) kmp_lib=sky130_magic; kmp_cell=sky130_fd_pr__nfet_01v8 ;;
  gf180mcuD) kmp_lib=gf180mcu_magic; kmp_cell=nfet_03v3 ;;
  ihp-sg13g2) kmp_lib=sg13g2_magic; kmp_cell=sg13_lv_nmos ;;
  ihp-sg13cmos5l) kmp_lib=sg13cmos5l_magic; kmp_cell=sg13_lv_nmos ;;
  *) kmp_lib=""; kmp_cell="" ;;
esac
if command -v klayout >/dev/null 2>&1; then
  kl_out="$(SMOKE_KMP_LIB="${kmp_lib}" SMOKE_KMP_CELL="${kmp_cell}" \
    QT_QPA_PLATFORM=offscreen klayout -z -nc -r "${REPO_ROOT}/scripts/klayout_check.py" 2>&1 || true)"
  if [ -n "${kl_tech}" ] && grep -qxF "TECH ${kl_tech}" <<<"${kl_out}"; then
    echo "OK  KLayout technology ${kl_tech}"
  else
    echo "FAIL  KLayout has no ${kl_tech:-${SMOKE_PDK}} technology (KLAYOUT_PATH is '${KLAYOUT_PATH:-unset}')"
    echo "      run: . ${DESIGNS}/.designinit"
    grep -v -e '^TECH' -e '^LIB' -e '^Loaded sky130' <<<"${kl_out}" | tail -5 | sed 's/^/      /' || true
    fail=1
  fi

  if [ -z "${kmp_lib}" ]; then
    echo "INFO  klayout-magic-pcells doesn't support ${SMOKE_PDK}, so KLayout has no Magic menu for it"
    if grep -q '^MENU ' <<<"${kl_out}"; then
      echo "WARN  KLayout loaded klayout-magic-pcells anyway (KLAYOUT_PATH is '${KLAYOUT_PATH:-unset}')"
    fi
  elif ! grep -qxF "LIB ${kmp_lib}" <<<"${kl_out}"; then
    echo "FAIL  KLayout has no ${kmp_lib} library (klayout-magic-pcells)"
    if [ ! -f "${plugin_dir}/grain.xml" ]; then
      echo "      ${plugin_dir} is missing: run git pull in the workspace"
    else
      case ":${KLAYOUT_PATH:-}:" in
        *":${DESIGNS}/klayout:"*)
          # Show KLayout's own messages. The doctor check below covers Magic and the PDK.
          grep -v -e '^TECH' -e '^LIB' -e '^MENU' -e '^Loaded sky130' <<<"${kl_out}" | tail -5 | sed 's/^/      /' || true ;;
        *) echo "      run: . ${DESIGNS}/.designinit" ;;
      esac
    fi
    fail=1
  else
    echo "OK  KLayout library ${kmp_lib} (klayout-magic-pcells ${plugin_tag:-of unknown version})"
    if grep -q '^MENUITEM Run Magic DRC' <<<"${kl_out}"; then
      echo "OK  KLayout Magic menu ($(grep -c '^MENUITEM ' <<<"${kl_out}") entries)"
    else
      echo "FAIL  KLayout has no Magic menu (KMP_MENU is '${KMP_MENU:-unset}'; KMP_MENU=0 leaves the menu out)"
      fail=1
    fi
    if grep -q "^PCELL ${kmp_cell} " <<<"${kl_out}"; then
      echo "OK  Magic built a ${kmp_cell} for KLayout"
    else
      echo "FAIL  ${kmp_lib} could not build ${kmp_cell}"
      grep -v -e '^TECH' -e '^LIB' -e '^MENU' -e '^Loaded sky130' <<<"${kl_out}" | tail -5 | sed 's/^/      /' || true
      fail=1
    fi
  fi

  if [ -n "${kmp_lib}" ]; then
    if doctor_out="$(PYTHONPATH="${plugin_dir}/python${PYTHONPATH:+:${PYTHONPATH}}" \
        python3 -m klayout_magic_pcells doctor 2>&1)"; then
      echo "OK  klayout-magic-pcells doctor"
    else
      echo "FAIL  klayout-magic-pcells doctor. Its findings:"
      grep -E 'PROBLEM|MISMATCH|MISSING|ERROR|error' <<<"${doctor_out}" | sed 's/^/      /' ||
        tail -5 <<<"${doctor_out}" | sed 's/^/      /'
      echo "      For the whole report, run: PYTHONPATH=${plugin_dir}/python python3 -m klayout_magic_pcells doctor"
      fail=1
    fi
  fi

  # Check the caller's own terminal too, but only when it is on the PDK
  # checked here and the plugin supports that PDK. If it is on another PDK,
  # the PDK block above has already said so, and the same fix covers KLayout.
  if [ -n "${kmp_lib}" ] && [ "${INHERITED_PDK}" = "${SMOKE_PDK}" ]; then
    case ":${INHERITED_KLAYOUT_PATH}:" in
      *":${DESIGNS}/klayout:"*) ;;
      *) echo "WARN  your shell's KLAYOUT_PATH does not include ${DESIGNS}/klayout, so a"
         echo "      KLayout started from it has no ${kmp_lib} library and no Magic menu."
         echo "      Running sak-pdk-script.sh resets KLAYOUT_PATH. Open a new terminal, or run:"
         echo "        . ${DESIGNS}/.designinit" ;;
    esac
    if [ "${INHERITED_KMP_PDKS}" != "${SMOKE_PDK}" ]; then
      echo "WARN  KMP_PDKS is '${INHERITED_KMP_PDKS}' in your shell, not ${SMOKE_PDK}; .designinit sets it"
    fi
    if [ "${INHERITED_KMP_DRC_MODE}" != "flat" ]; then
      echo "WARN  KMP_DRC_MODE is '${INHERITED_KMP_DRC_MODE}' in your shell, not flat. AD104-K's"
      echo "      pages expect Magic > Run Magic DRC... to open in Flat mode; .designinit sets it"
    fi
  fi
fi

echo "--- module helpers ---"
if declare -F mod >/dev/null 2>&1; then
  echo "OK  mod function loaded"
else
  echo "FAIL  mod function not defined — source common/.designinit"
  fail=1
fi

if [ -f "${DESIGNS}/scripts/add_module.sh" ]; then
  echo "OK  add_module.sh present"
else
  echo "FAIL  scripts/add_module.sh missing"
  fail=1
fi

if declare -F mod >/dev/null 2>&1; then
  list_out="$(mod 2>/dev/null || true)"
  if echo "${list_out}" | grep -q 'ic101_setup'; then
    echo "OK  mod lists ic101_setup"
  else
    echo "FAIL  mod did not list ic101_setup"
    fail=1
  fi

  here="$(pwd)"
  if mod ic101_setup >/dev/null 2>&1 && [ "$(pwd)" = "${DESIGNS}/modules/ic101_setup" ]; then
    echo "OK  mod ic101_setup"
  else
    echo "FAIL  mod ic101_setup (cwd=$(pwd))"
    fail=1
  fi
  cd "${here}" || true
fi

if [ "$fail" -eq 0 ]; then
  echo "=== All checks passed ==="
else
  echo "=== Some checks failed ==="
  exit 1
fi
