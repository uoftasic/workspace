# Run by smoke_test.sh as:
#   QT_QPA_PLATFORM=offscreen klayout -z -nc -r scripts/klayout_check.py
# -z gives KLayout a hidden main window, which the plugin needs for its Magic
# menu; under -zz or -b KLayout has no main window. The offscreen platform lets
# it run without a display. The script prints the technologies, the libraries
# and the Magic menu's entries, one per line. Then it builds the PCell named in
# SMOKE_KMP_CELL from the klayout-magic-pcells library named in SMOKE_KMP_LIB
# (sky130_fd_pr__nfet_01v8 from sky130_magic when they are unset). The plugin
# asks Magic for that cell. smoke_test.sh sets SMOKE_KMP_LIB to "" for a PDK
# that the plugin doesn't support, and nothing is built.
import os

import pya

kmp_lib = os.environ.get("SMOKE_KMP_LIB", "sky130_magic")
kmp_cell = os.environ.get("SMOKE_KMP_CELL", "sky130_fd_pr__nfet_01v8")

for name in pya.Technology.technology_names():
    print("TECH " + name)
for name in pya.Library.library_names():
    print("LIB " + name)

app = pya.Application.instance()
mw = app.main_window() if app is not None else None
if mw is not None and mw.menu().is_menu("kmp_magic_menu"):
    menu = mw.menu()
    print("MENU " + menu.action("kmp_magic_menu").title)
    for item in menu.items("kmp_magic_menu"):
        title = menu.action(item).title
        if title:
            print("MENUITEM " + title)

if kmp_lib and pya.Library.library_by_name(kmp_lib) is not None:
    layout = pya.Layout()
    cell = layout.create_cell(kmp_cell, kmp_lib, {})
    if cell is not None and not cell.bbox().empty():
        print("PCELL %s %s" % (kmp_cell, cell.dbbox()))
    else:
        print("PCELL none")
