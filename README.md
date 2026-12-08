# workspace

The shared open-source EDA workspace ([`uoftasic/workspace`](https://github.com/uoftasic/workspace)) for the [UofT ASIC Internal Education Initiative](https://edu.uoftasic.com/). You clone it once during [IC101](https://uoftasic.com/ic101/) and reuse it for every tool-heavy course.

Every course's manual, with its troubleshooting and labs, is linked from https://edu.uoftasic.com/. The IC101 manual at https://uoftasic.com/ic101/ covers setting up this workspace.

## Quick start

The tools run in a Docker container, and there are two ways to work in it. The main one is VS Code with its Dev Containers extension: VS Code itself runs inside the container, and the container's Linux desktop (the EDA desktop, with XSchem, KLayout and Magic) runs alongside. The other is that desktop on its own, in your browser, started with a script.

1. Install Docker Desktop; the [IC101 Docker guide](https://uoftasic.com/ic101/guide/install-docker.html) walks you through it. Then install [VS Code](https://code.visualstudio.com/) and its [Dev Containers](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) extension (`ms-vscode-remote.remote-containers`).
2. Clone this repo into a folder named `workspace`:
   ```bash
   git clone https://github.com/uoftasic/workspace.git workspace
   cd workspace
   ```
3. With Docker Desktop running, open the `workspace` folder in VS Code. When VS Code says the folder contains a Dev Container configuration file, click **Reopen in Container**. If you missed that message, run **Dev Containers: Reopen in Container** from the Command Palette (Ctrl+Shift+P, or Cmd+Shift+P on a Mac). The first time, Docker downloads the image, `hpretl/iic-osic-tools-devcontainer:2026.11` (3.8 GB). VS Code then runs inside the container, with this folder at `/foss/designs`. Your files stay in this folder on your computer, so they survive when the container is replaced, for example by **Dev Containers: Rebuild Container**.
4. The EDA desktop starts with the container. VS Code installs the [UofT ASIC Workbench](https://github.com/uoftasic/asic-workspace) extension in the container, which shows the desktop in a VS Code tab (run **UofT ASIC: Open EDA Desktop** from the Command Palette) and adds tool and course commands. VS Code also forwards the desktop to http://localhost:6080/ on your computer, where a browser can open it (password `abc123`); if port 6080 was taken, VS Code's **Ports** panel shows the address it used instead.
5. In a VS Code terminal (**Terminal > New Terminal**), check your tools:
   ```bash
   /foss/designs/scripts/smoke_test.sh
   mod                                 # list the course modules under modules/
   ```
   A passing smoke test ends with `=== All checks passed ===`.

New terminals load the environment, the SKY130 PDK and the `mod` command, on their own: the image runs the `.designinit` at the repo root, which sources `common/.designinit`. If `mod` says `command not found`, the terminal didn't; run `. /foss/designs/common/.designinit` in it. Running it twice does no harm.

### Without VS Code: the desktop in your browser

`scripts/start_vnc.sh` starts the same tools and desktop without VS Code.

1. With Docker Desktop running, on macOS or Linux, run `./scripts/start_vnc.sh` from the `workspace` folder. On Windows, double-click `scripts/start_vnc.bat`. The script pulls the IIC-OSIC-TOOLS image (`hpretl/iic-osic-tools:2026.11`) and starts a container named `asic-edu-osic`, with this repo mounted at `/foss/designs`. Running it again replaces the container with a fresh one. Your files under `/foss/designs` are kept, because they are the files in this folder on your computer; anything you saved elsewhere in the container is lost.
2. Open http://localhost/ in your browser. You get the EDA desktop, a Linux desktop running in the browser through noVNC. If it asks for a password, it's `abc123`.
3. In a terminal on the desktop, run the checks from Quick start step 5.

### Apple silicon Macs: Apple's `container` instead of Docker Desktop

On an M-series Mac with macOS 26 or later, you can use Apple's container runtime, [`apple/container`](https://github.com/apple/container), instead of Docker Desktop. It runs each container in its own lightweight VM; Docker Desktop runs all of them inside one shared Linux VM. On an Intel Mac or an older macOS, use Docker Desktop and the Quick start above.

VS Code's Dev Containers extension doesn't work with Apple's runtime, so with it you use the desktop through TigerVNC or a browser, as below. These steps replace Quick start steps 1, 3 and 4. Clone the repo first (Quick start step 2), and check your tools afterwards in a terminal on the desktop (Quick start step 5).

1. Install the signed `container-<version>-installer-signed.pkg` from the [releases page](https://github.com/apple/container/releases), or run `brew install container`.
2. Install the TigerVNC viewer: download `TigerVNC-<version>.dmg` from the newest folder of the [TigerVNC downloads](https://sourceforge.net/projects/tigervnc/files/stable/), open it, and drag **TigerVNC** into Applications.
3. From the workspace folder, run:
   ```bash
   ./scripts/start_vnc_apple.sh
   ```
   The first run starts Apple's container services, downloads a Linux kernel without asking, and pulls the image, which is about 7 GB. You get the same container as `scripts/start_vnc.sh` gives you (see "Without VS Code" above): it's named `asic-edu-osic` and has this repo at `/foss/designs`. Running the script again replaces the container with a fresh one.
4. When the desktop is ready, the script opens TigerVNC on `localhost::5901`. Enter the password `abc123`. If no window opens, open TigerVNC from Applications and connect to `localhost::5901` yourself (two colons: `5901` is a port). TigerVNC connects to the container's VNC server directly, without a browser. It also passes text both ways between your Mac's clipboard and the desktop's, so you can paste into a desktop terminal with Ctrl+Shift+V. To use the browser instead, go to http://localhost:8080/ (not port 80, which Apple's runtime can only use with root), or start with `VNC_CLIENT=browser ./scripts/start_vnc_apple.sh` and the script opens it for you.

macOS's own Screen Sharing app can also connect, but it can't paste from your Mac into this desktop, which is why the script uses TigerVNC.

The container gets half your Mac's RAM (between 4 and 16 GB) and all but two of its CPU cores. Apple's default is 1 GB, which is not enough for KLayout, Magic or LibreLane. To pick a different size, set `CONTAINER_MEMORY` and `CONTAINER_CPUS` when you run the script, for example `CONTAINER_MEMORY=12g CONTAINER_CPUS=6 ./scripts/start_vnc_apple.sh`. The new size applies to the container that run creates.

Run these in your Mac's own terminal, not the one on the EDA desktop:

```bash
container exec -it asic-edu-osic bash -l   # open a shell in the container
container stop asic-edu-osic               # stop the container and free its RAM; start_vnc_apple.sh starts a new one
container system stop                      # stop Apple's container services (stop the container first)
```

For later courses, `mod add <course>` clones `github.com/uoftasic/<course>` into `modules/<course>`, for example `mod add ad101`. See [`modules/README.md`](modules/README.md).

## KLayout and the Magic menu

KLayout in the workspace loads the [klayout-magic-pcells](https://github.com/uoftasic/klayout-magic-pcells) plugin, which the [AD104-K](https://uoftasic.com/ad104-k/) course uses. The plugin adds two things to KLayout:

- the `sky130_magic` library in the Libraries panel. Magic draws the devices in this library, so a transistor you place from it in KLayout is the one Magic's Devices menu would draw.
- a Magic menu, between Macros and Help, which runs Magic's design rule check (DRC), Magic's extraction, and a layout-versus-schematic check (LVS) with netgen on the layout you have open.

The plugin is part of this repo, in `klayout/salt/klayout-magic-pcells/`, at the release named in `klayout/PLUGIN_VERSION`. `git pull` updates it with the rest of the workspace, and the container doesn't need GitHub to load it. `common/.designinit` adds the `klayout/` folder to `KLAYOUT_PATH`, the list of folders where KLayout looks for technologies and packages. It does this for the four PDKs the plugin supports (sky130A, gf180mcuD, ihp-sg13g2 and ihp-sg13cmos5l) and not for asap7 or ics55, which have no Magic technology. The plugin keeps the cells it generates in `.cache/klayout-magic-pcells/` at the top of the repo. Git ignores that folder, and it survives a new container, like the rest of your files under `/foss/designs`.

If you start KLayout with the KLayout icon on the desktop, a file you open with File > Open shows the sky130A layer names. From a terminal, name the technology and the file: `klayout -e -n sky130A my_cell.gds` (`-e` opens KLayout in edit mode, and `-n sky130A` applies the sky130A technology to the file you name). In a KLayout started from a terminal, a file opened later with File > Open can show bare layer numbers instead; open it from a KLayout started with the icon, or name it on the command line.

The smoke test checks the plugin. Its last KLayout check is `doctor`, the plugin's self-check, which starts Magic. On a working setup the KLayout lines are these, with the version from `klayout/PLUGIN_VERSION`:

```
--- KLayout ---
OK  KLayout technology sky130A
OK  KLayout library sky130_magic (klayout-magic-pcells v0.6.5)
OK  KLayout Magic menu (8 entries)
OK  Magic built a sky130_fd_pr__nfet_01v8 for KLayout
OK  klayout-magic-pcells doctor
```

If KLayout has no Magic menu, the terminal you started it from didn't load `.designinit`, or you ran `sak-pdk-script.sh` (the image's script for switching PDKs) in that terminal afterwards; that script resets `KLAYOUT_PATH`. Open a new terminal, or run `. /foss/designs/common/.designinit` in that one, then start KLayout again from it.

To move the workspace to a later release of the plugin, a maintainer runs `scripts/update_klayout_plugin.sh <tag>` on the host (your own machine, outside the container), runs the smoke test in the container, and commits.

## Other PDKs: asap7 and ics55

The courses use sky130A. The image has five more PDKs: gf180mcuD, ihp-sg13g2 and ihp-sg13cmos5l, and two that are new in 2026.11, asap7 and ics55. To put a terminal on one of them:

```bash
export ASIC_EDU_PDK=asap7
. /foss/designs/.designinit
```

The VS Code extension's PDK picker sets `ASIC_EDU_PDK` the same way in the terminals and tools it starts. `scripts/smoke_test.sh asap7` checks a PDK other than sky130A. It prints an `INFO` line for each of ngspice, XSchem, Magic and netgen that the PDK has no setup for.

- **asap7** is a 7 nm FinFET PDK from Arizona State University and Arm for teaching and research. It is predictive, so nothing drawn in it can be manufactured. It has XSchem symbols, ngspice models (corners `tt`, `ff` and `ss`), a KLayout technology with a PCell library named `ASAP7`, KLayout DRC and LVS decks, and a LibreLane setup. It has no Magic technology and no netgen setup.
- **ics55** is the ICsprout 55 nm PDK, for digital design only. It has standard cells, a KLayout technology, KLayout DRC and LVS decks, and a LibreLane setup. ICsprout doesn't publish SPICE models, so ics55 has no ngspice or XSchem setup, and it has no Magic technology or netgen setup either.

What works with each, as checked in the 2026.11 image:

| | asap7 | ics55 |
|---|---|---|
| XSchem and ngspice | Yes. The inverter testbench in `/foss/pdks/asap7/libs.tech/xschem/asap7_tests` netlists and simulates. | No |
| KLayout | Technology `asap7`, the `ASAP7` PCells, `drc/asap7.lydrc` and `lvs/asap7.lvs` | Technology `ics55`, `drc/ics55_full_mask.drc` and `lvs/ics55.lvs` |
| Magic, netgen, klayout-magic-pcells | No | No |
| LibreLane | Yes, without the Magic and netgen steps | Yes, without the Magic and netgen steps, and with timing checked on estimated wire parasitics, because ics55 has no extraction rules |

`/foss/pdks/asap7/README.md` and `/foss/pdks/ics55/README.md` describe each PDK, and their LibreLane sections list the settings a design's `config.json` needs. `/foss/pdks/asap7/libs.tech/librelane/example` is a complete counter design: copy the folder, and run `librelane config.json` in the copy from a terminal on asap7. Two things to know before you start:

- The asap7 Liberty files measure time in picoseconds, so `CLOCK_PERIOD` in an asap7 LibreLane config is in ps (`1000` is 1 GHz). If you run Yosys by hand, give `abc` a delay target in ps, as in `abc -D 1000 -liberty <lib>`. Without one, `abc -liberty` on an asap7 Liberty file stops with `ABC failed with status 8B`. LibreLane's own synthesis of the example counter needed no such option.
- Both KLayout DRC decks report violations on a LibreLane counter whose routing and timing are clean: 26 on the asap7 example, 1767 on an ics55 counter. The PDK READMEs say which rules and cells they come from, and their LibreLane configs set `ERROR_ON_KLAYOUT_DRC` to `false` so that the flow finishes. KLayout LVS, with the commands in the PDK READMEs, matched both counters.

## What's in this repo

| Path | Purpose |
|------|---------|
| `.designinit` | Run by the image in every new terminal; it sources `common/.designinit` |
| `.devcontainer/` | VS Code Dev Containers config: the image, the desktop on port 6080, and `scripts/devcontainer/post_start.sh` on every start |
| `scripts/` | Scripts that launch the container (`start_vnc.sh` with Docker, `start_vnc_apple.sh` with Apple `container`), and helpers (noVNC, X11, clipboard, smoke test, `add_module.sh`) |
| `common/` | Shared environment: `.designinit` with `mod`, and `xschemrc` |
| `pdk/` | `volare.lock`, which records the SKY130 PDK and image tag |
| `modules/` | One folder per course (`mod`, `mod add <name>`, `mod <name>`) |
| `klayout/` | KLayout packages: the klayout-magic-pcells plugin, at the release named in `klayout/PLUGIN_VERSION` |
| `docker/` | noVNC landing page |

Every course that uses the workspace runs the same image and the same PDK. The toolchain is the IIC-OSIC-TOOLS image, maintained by IIC-JKU.
