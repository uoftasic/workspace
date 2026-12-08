# Gap table: ihp-sg13g2

This table compares Magic's DRC rules for ihp-sg13g2 with the PDK's KLayout DRC decks, one row per rule, and shows where they disagree. `tools/build_gaps.py` generates it; do not edit it by hand.

- **What a row is.** One rule, under the rule ID that Magic's why-text gives it (the why-text is the message Magic's DRC gives an error box, and the ID is the text in its last parentheses), under a name from `tests/gaps/aliases-ihp-sg13g2.json` where the two tools name the rule differently, under the KLayout name where Magic has no such rule, or under Magic's whole message where the message has no ID. The row gives the statements of Magic's tech file that check the rule, each KLayout deck's outputs for it (the report categories the deck writes), and what both engines reported on the test cases that target it.
- **How it is made.** Magic's rules come from `python/klayout_magic_pcells/data/pdk-ihp-sg13g2.json`. Each KLayout run below checked a layout of one box. Its report has a category for every rule the deck ran under its switches, and those categories are the deck's side of the table; a text scan of the deck gives each output's line and the switches it sits under. The two sides are joined on rule ID, with the mappings made by hand in `tests/gaps/aliases-ihp-sg13g2.json`. The test cases are the `gaps` set of the case suite (`tests/cases`): a clean control layout, and cases that each change one thing in it. Magic checked each case cell alone in all three styles, at most 15 cells per process; KLayout checked them on one sheet, 40 µm apart. A case's results are the rules reported on it and not on its control.
- **Image.** The pinned Docker image `hpretl/iic-osic-tools@sha256:bc8a36ad88a3c9a8edf24cb4fa97141aaa570e1243be50b28eb90f980498e380`, with Magic 8.3.706 and KLayout 0.30.14; PDK commit 63b8b4c4 (Magic tech 1.0.2).
- **Rebuild.** `scripts/gaps.sh --pdk ihp-sg13g2` rewrites this page; `scripts/gaps.sh --pdk ihp-sg13g2 --check` fails if it would change.

Each row has one status. The status and the value comparison take the `main` and `maximal` decks of `run_drc.py` as the KLayout side; the other decks have their own columns.

- **both**: Magic and the KLayout side both check the rule.
- **both, values differ**: both check it, with different values; the note gives both.
- **folded**: Magic checks the ID only inside a composite rule, such as `V1.a + 2 * M2.c`.
- **measured on other shapes**: both check it, on different shapes; the note says which.
- **same name for another check**: the name means a different rule on each side; the note says what each one checks.
- **in the deck, did not fire on its case**: a tool has the rule but reported nothing on the cases that break it; the note names the tool and the cases.
- **Magic only**: the KLayout side does not have the rule; the note says when another deck has it, or when Magic checks it only inside a composite rule.
- **KLayout only**: Magic has no such rule.

In the Magic column each statement reads `value [styles] :line`, with the styles F `drc(fast)`, U `drc(full)` and R `drc(routing)`; `in (...)` names the composite rule a value belongs to, and `as X` the ID under which Magic prints the rule. In a deck's column each output reads `name value [switch] :line`, where the switch is the condition around the output in the deck, and `only in` names the runs that report it when the deck has several. `:n` is a line of the tech file or deck, and – means none. The Tested column gives, for each case that targets the rule, the Magic styles and the KLayout runs that reported it there; `no` means none did.

## Counts

| Part | both | folded | same name for another check | in the deck, did not fire on its case | Magic only | KLayout only | total |
|---|---|---|---|---|---|---|---|
| Front end, Metal1, Via1, grid, pins | 87 | 5 | 0 | 4 | 2 | 67 | 165 |
| Other layers | 116 | 7 | 1 | 0 | 10 | 63 | 197 |
| all | 203 | 12 | 1 | 4 | 12 | 130 | 362 |

## KLayout runs

Each run checked a layout of one box; the last column counts the categories in its report. "The harness" is the plugin's parity harness (`tests/parity`).

| Run | What | Categories on one box |
|---|---|---|
| harness_main | run_drc.py --no_density --mp=1 --density_thr=1 (main and maximal decks, merged) | 570 |
| harness_maximal | run_drc.py --no_density --mp=1 --density_thr=1 (main and maximal decks, merged) | 272 |

Cases: 151 in the `gaps` set.

## Rules

### Front end, Metal1, Via1, grid, pins

| Rule | Status | Magic: value [styles] :line | main: name value [switch] :line | maximal: name value [switch] :line | Tested (case: what each engine reported) |
|---|---|---|---|---|---|
| Act.a | both | 0.15 [FUR] :139 | Act.a 0.15 [TABLES.include?('activ') \|\| FEOL] 5_5_activ.drc:32 | – | Act_a: Magic FUR, KLayout harness_main |
| Act.b | both | 0.21 [FUR] :140 | Act.b 0.21 [TABLES.include?('activ') \|\| FEOL] 5_5_activ.drc:39 | – | Act_b: Magic FUR, KLayout harness_main |
| Act.c | both | 0.23 [FUR] :143; 0.23 [FUR] :144; 0.23 [FUR] :145; 0.23 [FUR] :146 | – | Act.c 0.23 sg13g2_maximal.drc:2080 | Act_c: Magic FUR, KLayout harness_maximal |
| Act.d | both | 0.122 µm² [FUR] :148 | – | Act.d 0.122 sg13g2_maximal.drc:2083 | Act_d: Magic FUR, KLayout harness_maximal |
| Act.e | both | 0.15 µm² [U] :151 | – | Act.e 0.15 sg13g2_maximal.drc:2086 |  |
| Cnt.a | both | 0.16 [FUR] :289; 0.16 [FUR] :290; 0.16 [FUR] :291; 0.16 [FUR] :292; 0.16 [FUR] :293; 0.16 [FUR] :294; 11 more | Cnt.a 0.16 [TABLES.include?('cont') \|\| FEOL] 5_14_cont.drc:37 | – | Cnt_a: Magic FUR, KLayout harness_main; Cnt_big: Magic no, KLayout harness_main |
| Cnt.b | both | 0.18 [FUR] :319; 0.18 [FUR] :321; 0.18 [FUR] :323; 0.18 [FUR] :325 | Cnt.b 0.18 [TABLES.include?('cont') \|\| FEOL] 5_14_cont.drc:44 | – | Cnt_b: Magic FUR, KLayout harness_main |
| Cnt.b1 | KLayout only | – | – | Cnt.b1 0.2 sg13g2_maximal.drc:2266 | Cnt_b1: Magic no, KLayout harness_maximal |
| Cnt.c | both | 0.07 [FUR] :337; 0.07 [FUR] :339; 0.07 [FUR] :341; 0.02 [FUR] :344; 0.02 [FUR] :346; 0.02 [FUR] :348; 10 more | Cnt.c 0.07 [TABLES.include?('cont') \|\| FEOL & not PRECHECK_DRC] 5_14_cont.drc:53; Cnt.c.SRAM 0.006 [TABLES.include?('cont') \|\| FEOL & not PRECHECK_DRC] 5_14_cont.drc:70; Cnt.c.digibnd 0.05 [TABLES.include?('cont') \|\| FEOL & not PRECHECK_DRC] 5_14_cont.drc:62 | – | Cnt_c: Magic FUR, KLayout harness_main |
| Cnt.d | both | as Cnd.d 0.07 [FUR] :374 | Cnt.d 0.07 [TABLES.include?('cont') \|\| FEOL & not PRECHECK_DRC] 5_14_cont.drc:77 | – | Cnt_d: Magic FUR, KLayout harness_main |
| Cnt.e | both | 0.14 [FUR] :328 | Cnt.e 0.14 [TABLES.include?('cont') \|\| FEOL & not PRECHECK_DRC] 5_14_cont.drc:85 | – | Cnt_e: Magic FUR, KLayout harness_main |
| Cnt.f | both | 0.11 [FUR] :331; 0.11 [FUR] :333 | – | Cnt.f 0.11 sg13g2_maximal.drc:2269 | Cnt_f: Magic FUR, KLayout harness_maximal |
| Cnt.g | KLayout only | – | – | Cnt.g – sg13g2_maximal.drc:2272 | Cnt_g: Magic no, KLayout harness_maximal |
| Cnt.g1 | both | 0.09 [FUR] :392 | Cnt.g1 0.09 [TABLES.include?('cont') \|\| FEOL & not PRECHECK_DRC] 5_14_cont.drc:94 | – |  |
| Cnt.g2 | both | 0.09 [FUR] :394 | Cnt.g2 0.09 [TABLES.include?('cont') \|\| FEOL & not PRECHECK_DRC] 5_14_cont.drc:103 | – |  |
| Cnt.h | KLayout only | – | – | Cnt.h – sg13g2_maximal.drc:2275 | Cnt_h: Magic no, KLayout harness_maximal |
| Cnt.j | KLayout only | – | – | Cnt.j – sg13g2_maximal.drc:2278 | Cnt_j: Magic no, KLayout harness_maximal |
| CntB.a | KLayout only | – | CntB.a 0.16 [TABLES.include?('contbar') \|\| FEOL & not PRECHECK_DRC] 5_15_contbar.drc:32,33 | CntB.a 0.16 sg13g2_maximal.drc:2282 |  |
| CntB.a1 | KLayout only | – | CntB.a1 0.34 [TABLES.include?('contbar') \|\| FEOL & not PRECHECK_DRC] 5_15_contbar.drc:42 | CntB.a1 0.34 sg13g2_maximal.drc:2286 | CntB_a1: Magic no, KLayout harness_main,harness_maximal |
| CntB.b | in the deck, did not fire on its case: Magic reported nothing on CntB_b | 0.28 [FUR] :415 | – | CntB.b 0.28 sg13g2_maximal.drc:2289 | CntB_b: Magic no, KLayout harness_maximal |
| CntB.b1 | KLayout only | – | CntB.b1 0.36 [TABLES.include?('contbar') \|\| FEOL & not PRECHECK_DRC] 5_15_contbar.drc:50 | – |  |
| CntB.b2 | KLayout only | – | – | CntB.b2 0.22 sg13g2_maximal.drc:2292 | CntB_b2: Magic no, KLayout harness_maximal |
| CntB.c | KLayout only | – | – | CntB.c 0.07 sg13g2_maximal.drc:2295 |  |
| CntB.d | KLayout only | – | – | CntB.d 0.07 sg13g2_maximal.drc:2298 |  |
| CntB.e | KLayout only | – | – | CntB.e 0.14 sg13g2_maximal.drc:2301 |  |
| CntB.f | KLayout only | – | – | CntB.f 0.11 sg13g2_maximal.drc:2304 |  |
| CntB.g | KLayout only | – | – | CntB.g – sg13g2_maximal.drc:2307 |  |
| CntB.g1 | KLayout only | – | – | CntB.g1 0.09 sg13g2_maximal.drc:2310 |  |
| CntB.g2 | KLayout only | – | – | CntB.g2 0.09 sg13g2_maximal.drc:2313 |  |
| CntB.h | KLayout only | – | – | CntB.h – sg13g2_maximal.drc:2316 |  |
| CntB.h1 | in the deck, did not fire on its case: Magic reported nothing on CntB_h1 | 0.05 [FUR] :413 | CntB.h1 0.05 [TABLES.include?('contbar') \|\| FEOL & not PRECHECK_DRC] 5_15_contbar.drc:58 | – | CntB_h1: Magic no, KLayout harness_main |
| CntB.j | KLayout only | – | – | CntB.j – sg13g2_maximal.drc:2319 |  |
| exact_overlap | Magic only | – [FUR] :390; – [FUR] :474; – [FUR] :532; – [FUR] :590; – [FUR] :648; – [FUR] :706; 2 more | – | – |  |
| EXTB.a | KLayout only | – | – | EXTB.a 0.31 sg13g2_maximal.drc:2233 | EXTB_a: Magic no, KLayout harness_maximal |
| EXTB.b | KLayout only | – | – | EXTB.b 0.31 sg13g2_maximal.drc:2236 | EXTB_b: Magic no, KLayout harness_maximal |
| EXTB.c | both | 0.31 [U] :862 | – | EXTB.c 0.31 sg13g2_maximal.drc:2239 |  |
| forbidden.* | KLayout only | – | 11 names, e.g. forbidden.baspoly, forbidden.biwind, forbidden.colwind :43-43 | – | forbidden: Magic no, KLayout harness_main |
| Gat.a | both | 0.13 [FUR] :238 | Gat.a 0.13 [TABLES.include?('gatpoly') \|\| FEOL] 5_8_gatpoly.drc:32 | – | Gat_a: Magic FUR, KLayout harness_main |
| Gat.a1 | KLayout only | – | Gat.a1 0.13 [TABLES.include?('gatpoly') \|\| FEOL & not PRECHECK_DRC] 5_8_gatpoly.drc:55 | – | Gat_a1: Magic no, KLayout harness_main |
| Gat.a2 | KLayout only | – | Gat.a2 0.13 [TABLES.include?('gatpoly') \|\| FEOL & not PRECHECK_DRC] 5_8_gatpoly.drc:63 | – | Gat_a2: Magic no, KLayout harness_main |
| Gat.a3 | both | 0.45 [FUR] :219; 0.45 [FUR] :798; 0.3 [FUR] :801; 0.33 [FUR] :807 | – | Gat.a3 0.45 sg13g2_maximal.drc:2122 |  |
| Gat.a4 | both | 0.4 [FUR] :810 | – | Gat.a4 0.4 sg13g2_maximal.drc:2126 |  |
| Gat.b | both | 0.18 [FUR] :239 | Gat.b 0.18 [TABLES.include?('gatpoly') \|\| FEOL] 5_8_gatpoly.drc:39 | – | Gat_b: Magic FUR, KLayout harness_main |
| Gat.b1 | KLayout only | – | – | Gat.b1 0.25 sg13g2_maximal.drc:2129 | Gat_b1: Magic no, KLayout harness_maximal |
| Gat.c | both | 0.18 [FUR] :247; 0.13 [FUR] :249; 0.17 [FUR] :251 | – | Gat.c 0.18 sg13g2_maximal.drc:2133 | Gat_c: Magic FUR, KLayout harness_maximal |
| Gat.d | both | 0.07 [FUR] :241 | Gat.d 0.07 [TABLES.include?('gatpoly') \|\| FEOL] 5_8_gatpoly.drc:46 | – | Gat_d: Magic FUR, KLayout harness_main |
| Gat.e | both | 0.09 µm² [FUR] :259 | – | Gat.e 0.09 sg13g2_maximal.drc:2137 | Gat_e: Magic FUR, KLayout harness_maximal |
| Gat.f | both | – [FUR] :244 | – | Gat.f – sg13g2_maximal.drc:2140 |  |
| Gat.g | both | 0.16 [FUR] :257 | Gat.g 0.16 [TABLES.include?('gatpoly') \|\| FEOL & not PRECHECK_DRC] 5_8_gatpoly.drc:73 | – |  |
| grid.Acute | KLayout only | – | 193 names, e.g. activ_drw_Acute, activ_filler_Acute, activ_iopc_Acute :324-324 | – |  |
| grid.Angle45 | both | as x.2 45 [FUR] :255; 45 [FUR] :428; 45 [FUR] :486; 45 [FUR] :544; 45 [FUR] :602; 45 [FUR] :661; 2 more | 9 names, e.g. activ_drw_Angle45, gatpoly_drw_Angle45, metal1_drw_Angle45 :348-348 | – | angle_poly: Magic FUR, KLayout harness_main |
| grid.Angle90 | KLayout only | – | 8 names, e.g. cont_drw_Angle90, topvia1_drw_Angle90, topvia2_drw_Angle90 :336-336 | – |  |
| grid.Offgrid | KLayout only | – | 161 names, e.g. activ_drw_Offgrid, activ_filler_Offgrid, activ_iopc_Offgrid :47-47 | – |  |
| LU.a | both | 20 [U] :159 | – | LU.a 20 [latchUpRules] sg13g2_maximal.drc:2846 |  |
| LU.b | both | 20 [U] :155; 20 [U] :157 | LU.b 20 [TABLES.include?('latchup') \|\| FEOL & not PRECHECK_DRC] 7_2_latchup.drc:41 | – |  |
| LU.c | both | 6 [U] :161 | – | LU.c 6 [latchUpRules] sg13g2_maximal.drc:2853 |  |
| LU.c1 | both | as LU.c 6 [U] :161 | – | LU.c1 6 [latchUpRules] sg13g2_maximal.drc:2860 |  |
| LU.d | both | 6 [U] :163 | – | LU.d 6 [latchUpRules] sg13g2_maximal.drc:2867 |  |
| LU.d1 | both | as LU.d 6 [U] :163 | – | LU.d1 6 [latchUpRules] sg13g2_maximal.drc:2873 |  |
| M1.a | both | 0.16 [FUR] :423 | M1.a 0.16 [TABLES.include?('metal1') \|\| BEOL] 5_16_metal1.drc:32 | – | M1_a: Magic FUR, KLayout harness_main |
| M1.b | both | 0.18 [FUR] :424 | M1.b 0.18 [TABLES.include?('metal1') \|\| BEOL] 5_16_metal1.drc:39 | – | M1_b: Magic FUR, KLayout harness_main |
| M1.c | KLayout only | – | – | M1.c 0 sg13g2_maximal.drc:2322 | M1_c: Magic no, KLayout harness_maximal |
| M1.c1 | both | 0.05 [FUR] :377; 0.05 [FUR] :379; 0.05 [FUR] :381; 0.05 [FUR] :383; 0.05 [FUR] :385; 0.05 [FUR] :387 | – | M1.c1 0.05 sg13g2_maximal.drc:2328 |  |
| M1.d | both | 0.09 µm² [FUR] :426 | – | M1.d 0.09 sg13g2_maximal.drc:2331 | M1_d: Magic FUR, KLayout harness_maximal |
| M1.e | both | – [FU] :436; – [FU] :438 | M1.e 0.22 [TABLES.include?('metal1') \|\| BEOL & not PRECHECK_DRC] 5_16_metal1.drc:51 | – |  |
| M1.f | both | – [FU] :441; – [FU] :443 | M1.f 0.6 [TABLES.include?('metal1') \|\| BEOL & not PRECHECK_DRC] 5_16_metal1.drc:64 | – |  |
| M1.g | both | 0.2 [FUR] :430 | M1.g 0.2 [TABLES.include?('metal1') \|\| BEOL & not PRECHECK_DRC] 5_16_metal1.drc:76 | – |  |
| M1.i | KLayout only | – | M1.i 0.22 [TABLES.include?('metal1') \|\| BEOL & not PRECHECK_DRC] 5_16_metal1.drc:87 | – | M1_i: Magic no, KLayout harness_main |
| NBL.a | both | 1 [FU] :35 | – | NBL.a 1 sg13g2_maximal.drc:2065 |  |
| NBL.b | both | 1.5 [FU] :36 | NBL.b 1.5 [TABLES.include?('nbulay') \|\| FEOL & !PRECHECK_DRC && CONNECTIVITY_RULES] 5_3_nbulay.drc:35 | – |  |
| NBL.c | KLayout only | – | NBL.c 3.2 [TABLES.include?('nbulay') \|\| FEOL & !PRECHECK_DRC && CONNECTIVITY_RULES] 5_3_nbulay.drc:45 | – |  |
| NBL.d | both | 2.2 [FU] :40 | NBL.d 2.2 [TABLES.include?('nbulay') \|\| FEOL & !PRECHECK_DRC && CONNECTIVITY_RULES] 5_3_nbulay.drc:58 | – |  |
| NBL.e | both | 1 [FU] :42 | NBL.e 1 [TABLES.include?('nbulay') \|\| FEOL & !PRECHECK_DRC && CONNECTIVITY_RULES] 5_3_nbulay.drc:69 | – |  |
| NBL.f | both | 0.5 [FU] :44 | NBL.f 0.5 [TABLES.include?('nbulay') \|\| FEOL & !PRECHECK_DRC && CONNECTIVITY_RULES] 5_3_nbulay.drc:76 | – |  |
| NBLB.a | KLayout only | – | – | NBLB.a 1.5 sg13g2_maximal.drc:2068 |  |
| NBLB.b | KLayout only | – | – | NBLB.b 1 sg13g2_maximal.drc:2071 |  |
| NBLB.c | KLayout only | – | – | NBLB.c 1 sg13g2_maximal.drc:2074 |  |
| NBLB.d | KLayout only | – | – | NBLB.d 1.5 sg13g2_maximal.drc:2077 |  |
| nmosi.b | both | 1.24 [U] :52 | – | nmosi.b 1.24 sg13g2_maximal.drc:2649 |  |
| nmosi.c | both | – [U] :54 | – | nmosi.c 0.39 sg13g2_maximal.drc:2652 |  |
| nmosi.d | both | 0.62 [U] :60 | – | nmosi.d 0.62 sg13g2_maximal.drc:2655 |  |
| nmosi.f | KLayout only | – | – | nmosi.f 0.62 sg13g2_maximal.drc:2658 |  |
| nmosi.g | KLayout only | – | – | nmosi.g 0.15 sg13g2_maximal.drc:2663 |  |
| no_overlap | Magic only | – [FUR] :917 | – | – |  |
| nSDB.a | KLayout only | – | – | nSDB.a 0.31 sg13g2_maximal.drc:2221 | nSDB_a: Magic no, KLayout harness_maximal |
| nSDB.b | KLayout only | – | – | nSDB.b 0.31 sg13g2_maximal.drc:2224 | nSDB_b: Magic no, KLayout harness_maximal |
| nSDB.c | both | in (nSDB.c + overlaps) 0.66 [FUR] :224; in (nSDB.c + overlaps) 0.51 [FUR] :226; in (nSDB.c + overlaps) 0.69 [FUR] :228; in (nSDB.c + overlaps) 0.54 [FUR] :230 | – | nSDB.c 0.31 sg13g2_maximal.drc:2227 |  |
| nSDB.e | KLayout only | – | – | nSDB.e 0 sg13g2_maximal.drc:2230 |  |
| NW.a | both | 0.62 [FUR] :73 | – | NW.a 0.62 sg13g2_maximal.drc:2030 |  |
| NW.b | both | 0.62 [FUR] :76 | NW.b 0.62 [TABLES.include?('nwell') \|\| FEOL & !PRECHECK_DRC && CONNECTIVITY_RULES] 5_1_nwell.drc:33 | – |  |
| NW.b1 | KLayout only | – | NW.b1 1.8 [TABLES.include?('nwell') \|\| FEOL & !PRECHECK_DRC && CONNECTIVITY_RULES] 5_1_nwell.drc:44 | – | NW_b1: Magic no, KLayout harness_main |
| NW.c | both | 0.31 [FUR] :80; 0.27 [FUR] :87 | – | NW.c 0.31 sg13g2_maximal.drc:2033 | NW_c: Magic FUR, KLayout harness_maximal |
| NW.c1 | both | 0.62 [FUR] :93 | – | NW.c1 0.62 sg13g2_maximal.drc:2036; NW.c1.dig 0.31 sg13g2_maximal.drc:3048 |  |
| NW.d | both | 0.31 [FUR] :83; 0.27 [FUR] :89 | – | NW.d 0.31 sg13g2_maximal.drc:2039 | NW_d: Magic FUR, KLayout harness_maximal |
| NW.d1 | both | 0.62 [FUR] :95 | – | NW.d1 0.62 sg13g2_maximal.drc:2042; NW.d1.dig 0.31 sg13g2_maximal.drc:3051 |  |
| NW.e | both | 0.24 [FUR] :97 | – | NW.e 0.24 sg13g2_maximal.drc:2045 | NW_e: Magic FUR, KLayout harness_maximal |
| NW.e1 | both | 0.62 [FUR] :105; 0.62 [FUR] :112 | – | NW.e1 0.62 sg13g2_maximal.drc:2048; NW.e1.dig 0.24 sg13g2_maximal.drc:3054 |  |
| NW.f | both | 0.24 [FUR] :101 | – | NW.f 0.24 sg13g2_maximal.drc:2053 | NW_f: Magic FUR, KLayout harness_maximal |
| NW.f1 | both | 0.62 [FUR] :103 | NW.f1 0.62 [TABLES.include?('nwell') \|\| FEOL & !PRECHECK_DRC] 5_1_nwell.drc:63; NW.f1.digibnd 0.24 [TABLES.include?('nwell') \|\| FEOL & !PRECHECK_DRC] 5_1_nwell.drc:73 | – |  |
| Pin.a | KLayout only | – | Pin.a 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – | Pin_a: Magic no, KLayout harness_main |
| Pin.b | KLayout only | – | Pin.b 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – |  |
| Pin.e | KLayout only | – | Pin.e 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – | Pin_e: Magic no, KLayout harness_main |
| Pin.f_M2 | KLayout only | – | Pin.f_M2 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – |  |
| Pin.f_M3 | KLayout only | – | Pin.f_M3 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – |  |
| Pin.f_M4 | KLayout only | – | Pin.f_M4 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – |  |
| Pin.f_M5 | KLayout only | – | Pin.f_M5 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – |  |
| Pin.g | KLayout only | – | Pin.g 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – |  |
| Pin.h | KLayout only | – | Pin.h 0 [TABLES.include?('pin') \|\| PIN] 7_4_pin.drc:41 | – |  |
| pSD.a | KLayout only | – | – | pSD.a 0.31 sg13g2_maximal.drc:2162 | pSD_a: Magic no, KLayout harness_maximal |
| pSD.b | KLayout only | – | – | pSD.b 0.31 sg13g2_maximal.drc:2165 | pSD_b: Magic no, KLayout harness_maximal |
| pSD.c | folded: Magic checks it only inside a composite rule | in (Rsil.d + Rsil.e + pSD.c) 0.54 [FUR] :834 | – | pSD.c 0.18 sg13g2_maximal.drc:2168 | pSD_c: Magic no, KLayout harness_maximal |
| pSD.c1 | folded: Magic checks it only inside a composite rule | in (pSD.j + pSD.c1) 0.33 [FUR] :204; in (pSD.j1 + pSD.c1) 0.43 [FUR] :208; in (Seal.b - pSD.c1) 4.87 [U] :401; in (Rsil.d + Rsil.e + pSD.c1) 0.39 [FUR] :836 | pSD.c1 0.03 [TABLES.include?('psd') \|\| FEOL & not PRECHECK_DRC] 5_10_psd.drc:34 | – |  |
| pSD.d | KLayout only | – | – | pSD.d 0.18 sg13g2_maximal.drc:2171 | pSD_d: Magic no, KLayout harness_maximal |
| pSD.d1 | folded: Magic checks it only inside a composite rule | in (pSD.i + pSD.d1) 0.33 [FUR] :197; in (pSD.i1 + pSD.d1) 0.43 [FUR] :200 | – | pSD.d1 0.03 sg13g2_maximal.drc:2174 |  |
| pSD.e | both | as pSD.e/f 0.3 [U] :190; as pSD.e/f 0.3 [FUR] :193 | – | pSD.e 0.3 sg13g2_maximal.drc:2181 |  |
| pSD.f | both | as pSD.e/f 0.3 [U] :190; as pSD.e/f 0.3 [FUR] :193 | – | pSD.f 0.3 sg13g2_maximal.drc:2187 |  |
| pSD.g | both | 0.09 µm² [U] :189 | – | pSD.g 0.09 sg13g2_maximal.drc:2193 |  |
| pSD.i | both | in (pSD.i + pSD.d1) 0.33 [FUR] :197; 0.3 [FUR] :199; 0.3 [FUR] :202; 0.3 [FUR] :212 | – | pSD.i 0.3 sg13g2_maximal.drc:2197 | pSD_i_psd: Magic no, KLayout harness_maximal; pSD_i_tap: Magic FUR, KLayout harness_maximal |
| pSD.i1 | both | in (pSD.i1 + pSD.d1) 0.43 [FUR] :200; 0.4 [FUR] :213 | – | pSD.i1 0.4 sg13g2_maximal.drc:2200 |  |
| pSD.j | both | in (pSD.j + pSD.c1) 0.33 [FUR] :204; 0.3 [FUR] :206; 0.3 [FUR] :215 | – | pSD.j 0.3 sg13g2_maximal.drc:2203 |  |
| pSD.j1 | both | in (pSD.j1 + pSD.c1) 0.43 [FUR] :208; 0.4 [FUR] :216 | – | pSD.j1 0.4 sg13g2_maximal.drc:2206 |  |
| pSD.k | KLayout only | – | – | pSD.k 0.25 sg13g2_maximal.drc:2209 | pSD_k: Magic no, KLayout harness_maximal |
| pSD.l | KLayout only | – | – | pSD.l 0.25 sg13g2_maximal.drc:2212 | pSD_l: Magic no, KLayout harness_maximal |
| pSD.m | both | in (pSD.m + pSD.n) 0.36 [FUR] :854 | – | pSD.m 0.18 sg13g2_maximal.drc:2215 |  |
| pSD.n | folded: Magic checks it only inside a composite rule | in (pSD.m + pSD.n) 0.36 [FUR] :854 | – | pSD.n 0.18 sg13g2_maximal.drc:2218 |  |
| PWB.a | both | 0.62 [FUR] :118 | – | PWB.a 0.62 sg13g2_maximal.drc:2056 |  |
| PWB.b | both | as PWB.a 0.62 [FUR] :119 | – | PWB.b 0.62 sg13g2_maximal.drc:2059 | PWB_b: Magic FUR, KLayout harness_maximal |
| PWB.c | both | 0.62 [FUR] :120 | – | PWB.c 0.62 sg13g2_maximal.drc:2062 |  |
| PWB.e | both | 0.31 [FUR] :122 | PWB.e 0.31 [TABLES.include?('pwellblock') \|\| FEOL & not PRECHECK_DRC] 5_2_pwellblock.drc:34 | – |  |
| PWB.e1 | both | 0.62 [FUR] :124 | PWB.e1 0.62 [TABLES.include?('pwellblock') \|\| FEOL & not PRECHECK_DRC] 5_2_pwellblock.drc:44 | – |  |
| PWB.f | both | 0.24 [FUR] :126; 0.62 [FUR] :128 | PWB.f 0.24 [TABLES.include?('pwellblock') \|\| FEOL & not PRECHECK_DRC] 5_2_pwellblock.drc:54 | – |  |
| PWB.f1 | KLayout only | – | PWB.f1 0.62 [TABLES.include?('pwellblock') \|\| FEOL & not PRECHECK_DRC] 5_2_pwellblock.drc:65 | – |  |
| Rhi.a | both | 0.5 [FUR] :849 | – | Rhi.a 0.5 sg13g2_maximal.drc:2628 |  |
| Rhi.b | KLayout only | – | – | Rhi.b – sg13g2_maximal.drc:2631 |  |
| Rhi.c | KLayout only | – | – | Rhi.c 0.18 sg13g2_maximal.drc:2634 |  |
| Rhi.d | both | 0.2 [FUR] :850 | – | Rhi.d 0.2 sg13g2_maximal.drc:2639 |  |
| Rhi.e | KLayout only | – | – | Rhi.e 0.18 sg13g2_maximal.drc:2643 |  |
| Rhi.f | both | 0.5 [FUR] :852 | – | Rhi.f 0.5 sg13g2_maximal.drc:2646 |  |
| Rppd.a | both | 0.5 [FUR] :844 | – | Rppd.a 0.5 sg13g2_maximal.drc:2610 |  |
| Rppd.b | KLayout only | – | – | Rppd.b 0.18 sg13g2_maximal.drc:2613 |  |
| Rppd.c | both | 0.2 [FUR] :845 | – | Rppd.c 0.2 sg13g2_maximal.drc:2618 |  |
| Rppd.d | KLayout only | – | – | Rppd.d 0.18 sg13g2_maximal.drc:2622 |  |
| Rppd.e | both | 0.5 [FUR] :847 | – | Rppd.e 0.5 sg13g2_maximal.drc:2625 |  |
| Rsil.a | both | 0.5 [FUR] :829 | – | Rsil.a 0.5 sg13g2_maximal.drc:2591 |  |
| Rsil.b | both | 0.12 [FUR] :830 | – | Rsil.b 0.12 sg13g2_maximal.drc:2594 |  |
| Rsil.c | KLayout only | – | – | Rsil.c 0 sg13g2_maximal.drc:2598 |  |
| Rsil.d | both | in (Rsil.d + Rsil.e + pSD.c) 0.54 [FUR] :834; in (Rsil.d + Rsil.e + pSD.c1) 0.39 [FUR] :836 | – | Rsil.d 0.18 sg13g2_maximal.drc:2601 |  |
| Rsil.e | folded: Magic checks it only inside a composite rule | in (Rsil.d + Rsil.e + pSD.c) 0.54 [FUR] :834; in (Rsil.d + Rsil.e + pSD.c1) 0.39 [FUR] :836 | – | Rsil.e 0.18 sg13g2_maximal.drc:2604 |  |
| Rsil.f | both | 0.5 [FUR] :832 | – | Rsil.f 0.5 sg13g2_maximal.drc:2607 |  |
| Sal.a | KLayout only | – | – | Sal.a 0.42 sg13g2_maximal.drc:2242 | Sal_a: Magic no, KLayout harness_maximal |
| Sal.b | both | 0.42 [FUR] :856 | – | Sal.b 0.42 sg13g2_maximal.drc:2245 |  |
| Sal.c | both | in (Sal.c + Sal.d) 0.4 [FUR] :873; in (Sal.c + Sal.d) 0.4 [FUR] :875; in (Sal.c + Sal.d) 0.48 [FUR] :878; in (Sal.c + Sal.d) 0.48 [FUR] :880; in (Sal.c + Sal.d) 0.52 [FUR] :883; in (Sal.c + Sal.d) 0.52 [FUR] :885; 2 more | – | Sal.c 0.2 sg13g2_maximal.drc:2249 |  |
| Sal.d | both | in (Sal.c + Sal.d) 0.4 [FUR] :873; in (Sal.c + Sal.d) 0.4 [FUR] :875; in (Sal.c + Sal.d) 0.48 [FUR] :878; in (Sal.c + Sal.d) 0.48 [FUR] :880; in (Sal.c + Sal.d) 0.52 [FUR] :883; in (Sal.c + Sal.d) 0.52 [FUR] :885; 3 more | – | Sal.d 0.2 sg13g2_maximal.drc:2254 |  |
| Sal.e | KLayout only | – | – | Sal.e 0.2 sg13g2_maximal.drc:2258 | Sal_e: Magic no, KLayout harness_maximal |
| TGO.a | KLayout only | – | – | TGO.a 0.27 sg13g2_maximal.drc:2105 | TGO_a: Magic no, KLayout harness_maximal |
| TGO.b | KLayout only | – | – | TGO.b 0.27 sg13g2_maximal.drc:2108 | TGO_b: Magic no, KLayout harness_maximal |
| TGO.c | both | 0.34 [FUR] :816; 0.34 [FUR] :818 | – | TGO.c 0.34 sg13g2_maximal.drc:2112 |  |
| TGO.d | both | 0.34 [FUR] :820; 0.34 [FUR] :822 | – | TGO.d 0.34 sg13g2_maximal.drc:2115 |  |
| TGO.e | KLayout only | – | – | TGO.e 0.86 sg13g2_maximal.drc:2118 | TGO_e: Magic no, KLayout harness_maximal |
| TGO.f | KLayout only | – | TGO.f 0.86 [TABLES.include?('thickgateox') \|\| FEOL] 5_7_thickgateox.drc:32 | – | TGO_f: Magic no, KLayout harness_main |
| V1.a | in the deck, did not fire on its case: Magic reported nothing on V1_a, V1_big | in (V1.a + 2 * M2.c) 0.2 [FUR] :465 | V1.a 0.19 [TABLES.include?('via1') \|\| BEOL] 5_19_via1.drc:37 | – | V1_a: Magic no, KLayout harness_main; V1_big: Magic no, KLayout harness_main |
| V1.b | in the deck, did not fire on its case: Magic reported nothing on V1_b | in (V1.b - 2 * M2.c) 0.21 [FUR] :466 | V1.b 0.22 [TABLES.include?('via1') \|\| BEOL] 5_19_via1.drc:47 | – | V1_b: Magic no, KLayout harness_main |
| V1.b1 | KLayout only | – | – | V1.b1 0.29 sg13g2_maximal.drc:2456 | V1_b1: Magic no, KLayout harness_maximal |
| V1.c | both | in (V1.c - M2.c) 0.005 [FUR] :467 | V1.c 0.01 [TABLES.include?('via1') \|\| BEOL & not PRECHECK_DRC] 5_19_via1.drc:55 | – | V1_c: Magic FUR, KLayout harness_main |
| V1.c1 | both | in (V1.c1 - M2.c) 0.045 [FUR] :469 | – | V1.c1 0.05 sg13g2_maximal.drc:2463 |  |

### Other layers

| Rule | Status | Magic: value [styles] :line | main: name value [switch] :line | maximal: name value [switch] :line | Tested (case: what each engine reported) |
|---|---|---|---|---|---|
| AFil.a | both | 5 [U] :167 | – | AFil.a 5 [fillerRules] sg13g2_maximal.drc:2091 |  |
| AFil.a1 | both | 1 [U] :166 | – | AFil.a1 1 [fillerRules] sg13g2_maximal.drc:2094 |  |
| AFil.b | both | 0.42 [U] :168 | – | AFil.b 0.42 [fillerRules] sg13g2_maximal.drc:2097 |  |
| AFil.c | both | 1.1 [U] :172; 1.1 [U] :174; 1.1 [U] :176 | AFil.c 1.1 [TABLES.include?('activfiller') \|\| FEOL & not PRECHECK_DRC] 5_6_activfiller.drc:49 | – |  |
| AFil.c1 | both | 0.42 [U] :170 | AFil.c1 0.42 [TABLES.include?('activfiller') \|\| FEOL] 5_6_activfiller.drc:41 | – |  |
| AFil.d | both | 1 [U] :178; 1 [U] :180 | AFil.d 1 [TABLES.include?('activfiller') \|\| FEOL & not PRECHECK_DRC] 5_6_activfiller.drc:60 | – |  |
| AFil.e | both | 1 [U] :182 | AFil.e 1 [TABLES.include?('activfiller') \|\| FEOL & not PRECHECK_DRC] 5_6_activfiller.drc:71 | – |  |
| AFil.i | both | 1.5 [FUR] :130; 1.5 [FUR] :132 | – | AFil.i 1.5 [fillerRules] sg13g2_maximal.drc:2100 |  |
| AFil.i.angle | same name for another check: Magic prints AFil.i for a rule that allows only 90-degree angles on Activ fill, which IHP's SG13G2 layout rules (Rev. 0.4) do not have; their AFil.i, which the maximal deck checks, is the 1.50 µm Activ:filler space to PWell:block (row AFil.i). KLayout checks Activ:filler for acute angles only | as AFil.i 90 [U] :184 | – | – |  |
| AFil.j | KLayout only | – | AFil.j 0.25 [TABLES.include?('activfiller') \|\| FEOL & not PRECHECK_DRC] 5_6_activfiller.drc:82 | – |  |
| GFil.a | both | 5 [FUR] :264 | – | GFil.a 5 [fillerRules] sg13g2_maximal.drc:2145 |  |
| GFil.b | both | 0.7 [FUR] :263 | – | GFil.b 0.7 [fillerRules] sg13g2_maximal.drc:2148 |  |
| GFil.c | both | 0.8 [FUR] :265 | – | GFil.c 0.8 [fillerRules] sg13g2_maximal.drc:2151 |  |
| GFil.d | both | 1.1 [FUR] :268 | GFil.d 1.1 [TABLES.include?('gatpolyfiller') \|\| FEOL] 5_9_gatpolyfiller.drc:41 | – |  |
| GFil.e | both | 1.1 [FUR] :270; 1.1 [FUR] :272; 1.1 [FUR] :274; 1.1 [FUR] :276 | GFil.e 1.1 [TABLES.include?('gatpolyfiller') \|\| FEOL & not PRECHECK_DRC] 5_9_gatpolyfiller.drc:51 | – |  |
| GFil.f | both | 1.1 [FUR] :278 | – | GFil.f 1.1 [fillerRules] sg13g2_maximal.drc:2154 |  |
| GFil.i | KLayout only | – | GFil.i 400 [TABLES.include?('gatpolyfiller') \|\| FEOL & not PRECHECK_DRC] 5_9_gatpolyfiller.drc:58 | – |  |
| GFil.j | both | 0.18 [FUR] :280 | – | GFil.j 0.18 [fillerRules] sg13g2_maximal.drc:2157 |  |
| GFil.k | Magic only | 90 [FUR] :281 | – | – |  |
| LBE.a | KLayout only | – | LBE.a 100 [TABLES.include?('lbe') \|\| BEOL] 9_1_lbe.drc:33 | – |  |
| LBE.b | KLayout only | – | LBE.b 1500 [TABLES.include?('lbe') \|\| BEOL] 9_1_lbe.drc:40 | – |  |
| LBE.b1 | KLayout only | – | LBE.b1 250000 [TABLES.include?('lbe') \|\| BEOL] 9_1_lbe.drc:47 | – |  |
| LBE.b2 | KLayout only | – | – | LBE.b2 30000 sg13g2_maximal.drc:3057 |  |
| LBE.c | KLayout only | – | LBE.c 100 [TABLES.include?('lbe') \|\| BEOL] 9_1_lbe.drc:54 | – |  |
| LBE.d | KLayout only | – | LBE.d 150 [TABLES.include?('lbe') \|\| BEOL] 9_1_lbe.drc:61 | – |  |
| LBE.e | KLayout only | – | – | LBE.e.Passiv 50 sg13g2_maximal.drc:3063; LBE.e.dfPad 50 sg13g2_maximal.drc:3060 |  |
| LBE.f | KLayout only | – | – | LBE.f 30 sg13g2_maximal.drc:3066 |  |
| LBE.h | KLayout only | – | LBE.h – [TABLES.include?('lbe') \|\| BEOL] 9_1_lbe.drc:67 | – |  |
| M2.a | both | 0.2 [FUR] :482 | M2.a 0.2 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:41 | – |  |
| M2.b | both | 0.21 [FUR] :483 | M2.b 0.21 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:48 | – |  |
| M2.c | folded: Magic checks it only inside a composite rule | in (V1.a + 2 * M2.c) 0.2 [FUR] :465; in (V1.b - 2 * M2.c) 0.21 [FUR] :466; in (V1.c - M2.c) 0.005 [FUR] :467; in (V1.c1 - M2.c) 0.045 [FUR] :469; in (M2.c1 - M2.c) 0.045 [FUR] :471 | – | M2.c 0.005 sg13g2_maximal.drc:2335 |  |
| M2.c1 | both | in (M2.c1 - M2.c) 0.045 [FUR] :471 | – | M2.c1 0.05 sg13g2_maximal.drc:2341 |  |
| M2.d | both | 0.144 µm² [FUR] :484 | – | M2.d 0.144 sg13g2_maximal.drc:2344 |  |
| M2.e | both | – [FU] :494; – [FU] :496 | M2.e 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:60 | – |  |
| M2.f | both | – [FU] :499; – [FU] :501 | M2.f 0.6 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:72 | – |  |
| M2.g | both | 0.24 [FUR] :488 | M2.g 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:84 | – |  |
| M2.i | KLayout only | – | M2.i 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:95 | – |  |
| M3.a | both | 0.2 [FUR] :540 | M3.a 0.2 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:41 | – |  |
| M3.b | both | 0.21 [FUR] :541 | M3.b 0.21 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:48 | – |  |
| M3.c | KLayout only | – | – | M3.c 0.005 sg13g2_maximal.drc:2348 |  |
| M3.c1 | both | in (M3.c1 - V2.c) 0.045 [FUR] :529 | – | M3.c1 0.05 sg13g2_maximal.drc:2354 |  |
| M3.d | both | 0.144 µm² [FUR] :542 | – | M3.d 0.144 sg13g2_maximal.drc:2357 |  |
| M3.e | both | – [FU] :552; – [FU] :554 | M3.e 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:60 | – |  |
| M3.f | both | – [FU] :557; – [FU] :559 | M3.f 0.6 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:72 | – |  |
| M3.g | both | 0.24 [FUR] :546 | M3.g 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:84 | – |  |
| M3.i | KLayout only | – | M3.i 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:95 | – |  |
| M4.a | both | 0.2 [FUR] :598 | M4.a 0.2 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:41 | – |  |
| M4.b | both | 0.21 [FUR] :599 | M4.b 0.21 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:48 | – |  |
| M4.c | KLayout only | – | – | M4.c 0.005 sg13g2_maximal.drc:2361 |  |
| M4.c1 | both | in (M4.c1 - V3.c) 0.045 [FUR] :587 | – | M4.c1 0.05 sg13g2_maximal.drc:2367 |  |
| M4.d | both | 0.144 µm² [FUR] :600 | – | M4.d 0.144 sg13g2_maximal.drc:2370 |  |
| M4.e | both | – [FU] :610; – [FU] :612 | M4.e 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:60 | – |  |
| M4.f | both | – [FU] :615; – [FU] :617 | M4.f 0.6 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:72 | – |  |
| M4.g | both | 0.24 [FUR] :604 | M4.g 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:84 | – |  |
| M4.i | KLayout only | – | M4.i 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:95 | – |  |
| M5.a | both | 0.2 [FUR] :656 | M5.a 0.2 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:41 | – |  |
| M5.b | both | 0.21 [FUR] :657; in (MIM.c + MIM.d + M5.b) 1.117 [FUR] :918 | M5.b 0.21 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:48 | – |  |
| M5.c | KLayout only | – | – | M5.c 0.005 sg13g2_maximal.drc:2374 |  |
| M5.c1 | both | in (M5.c1 - V4.c) 0.045 [FUR] :645 | – | M5.c1 0.05 sg13g2_maximal.drc:2380 |  |
| M5.d | both | 0.144 µm² [FUR] :659 | – | M5.d 0.144 sg13g2_maximal.drc:2383 |  |
| M5.e | both | – [FU] :669; – [FU] :671 | M5.e 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:60 | – |  |
| M5.f | both | – [FU] :674; – [FU] :676 | M5.f 0.6 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:72 | – |  |
| M5.g | both | 0.24 [FUR] :663 | M5.g 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:84 | – |  |
| M5.i | KLayout only | – | M5.i 0.24 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:95 | – |  |
| MFil.a1 | both | 1 [FUR] :447; 1 [FUR] :505; 1 [FUR] :563; 1 [FUR] :621; 1 [FUR] :680 | – | 5 names, e.g. M1Fil.a1, M2Fil.a1, M3Fil.a1 :2389-2438 |  |
| MFil.a2 | both | 5 [FUR] :448; 5 [FUR] :506; 5 [FUR] :564; 5 [FUR] :622; 5 [FUR] :681 | 5 names, e.g. M1Fil.a2, M2Fil.a2, M3Fil.a2 :57-57 | – |  |
| MFil.b | both | 0.42 [FUR] :449; 0.42 [FUR] :507; 0.42 [FUR] :565; 0.42 [FUR] :623; 0.42 [FUR] :682 | 5 names, e.g. M1Fil.b, M2Fil.b, M3Fil.b :48-48 | 5 names, e.g. M1Fil.b, M2Fil.b, M3Fil.b :2392-2441 |  |
| MFil.c | both | 0.42 [FUR] :450; 0.42 [FUR] :508; 0.42 [FUR] :566; 0.42 [FUR] :624; 0.42 [FUR] :683 | 5 names, e.g. M1Fil.c, M2Fil.c, M3Fil.c :47-47 | – |  |
| MFil.d | both | 1 [FUR] :452; 1 [FUR] :510; 1 [FUR] :568; 1 [FUR] :626; 1 [FUR] :685 | – | 5 names, e.g. M1Fil.d, M2Fil.d, M3Fil.d :2395-2444 |  |
| MFil.i | Magic only | 90 [FUR] :454; 90 [FUR] :512; 90 [FUR] :570; 90 [FUR] :628; 90 [FUR] :687 | – | – |  |
| MIM.a | both | 1.14 [FUR] :900 | MIM.a 1.14 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:41 | MIM.a 1.14 sg13g2_maximal.drc:2825 |  |
| MIM.b | both | 0.6 [FUR] :901 | MIM.b 0.6 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:48 | MIM.b 0.6 sg13g2_maximal.drc:2828 |  |
| MIM.c | both | 0.6 [FUR] :904; in (MIM.c + MIM.d + M5.b) 1.117 [FUR] :918 | MIM.c 0.6 [TABLES.include?('mim') \|\| BEOL & not PRECHECK_DRC] 6_11_mim.drc:35 | – |  |
| MIM.d | folded: Magic checks it only inside a composite rule | in (TV1.a + 2 * MIM.d) 1.14 [FUR] :913; in (MIM.c + MIM.d + M5.b) 1.117 [FUR] :918 | MIM.d 0.36 [TABLES.include?('mim') \|\| BEOL & not PRECHECK_DRC] 6_11_mim.drc:44 | – |  |
| MIM.e | both | 0.6 [U] :930 | MIM.e 0.6 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:60 | MIM.e 0.6 sg13g2_maximal.drc:2831 |  |
| MIM.f | both | 1.3 µm² [FUR] :907 | MIM.f 1.3 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:72 | MIM.f 1.3 sg13g2_maximal.drc:2834 |  |
| MIM.g | KLayout only | – | MIM.g 5625 [TABLES.include?('metaln') \|\| BEOL] 5_17_metaln.drc:84 | MIM.g 5625 sg13g2_maximal.drc:2837 |  |
| MIM.h | both | – [U] :927 | – | MIM.h – sg13g2_maximal.drc:2840 |  |
| MIM.i | Magic only | 0.81 [FUR] :923 | – | – |  |
| MIM.rect | Magic only | – [FUR] :902 | – | – |  |
| No unrelated diffusion or well may exist in the NPN area () | Magic only | – [U] :963 | – | – |  |
| npn13G2.a | both | 0.9 [FUR] :941; 0.063 µm² [FUR] :942 | – | npn13G2.a 0.9 sg13g2_maximal.drc:2576 |  |
| npn13G2.bR | KLayout only | – | npn13G2.bR – [TABLES.include?('npnsubstratetie') \|\| FEOL & not PRECHECK_DRC & RECOMMENDED] 6_1_npnsubstratetie.drc:35 | – |  |
| npn13G2.w | Magic only | 0.07 [FUR] :939; 0.07 [FUR] :940 | – | – |  |
| npn13G2L.a | both | 0.07 µm² [FUR] :948 | – | npn13G2L.a 1 sg13g2_maximal.drc:2579 |  |
| npn13G2L.b | both | 2.5 [FUR] :947 | – | npn13G2L.b 2.5 sg13g2_maximal.drc:2582 |  |
| npn13G2L.cR | KLayout only | – | npn13G2L.cR – [TABLES.include?('npnsubstratetie') \|\| FEOL & not PRECHECK_DRC & RECOMMENDED] 6_1_npnsubstratetie.drc:45 | – |  |
| npn13G2L.w | Magic only | 0.07 [FUR] :945; 0.07 [FUR] :946 | – | – |  |
| npn13G2V.a | both | 0.12 µm² [FUR] :954 | – | npn13G2V.a 1 sg13g2_maximal.drc:2585 |  |
| npn13G2V.b | both | 5 [FUR] :953 | – | npn13G2V.b 5 sg13g2_maximal.drc:2588 |  |
| npn13G2V.cR | KLayout only | – | npn13G2V.cR – [TABLES.include?('npnsubstratetie') \|\| FEOL & not PRECHECK_DRC & RECOMMENDED] 6_1_npnsubstratetie.drc:55 | – |  |
| npn13G2V.w | Magic only | 0.12 [FUR] :951; 0.12 [FUR] :952 | – | – |  |
| npnG2.b | KLayout only | – | – | npnG2.b – sg13g2_maximal.drc:2546 |  |
| npnG2.c | KLayout only | – | – | npnG2.c 0.2 sg13g2_maximal.drc:2549 |  |
| npnG2.d | both | 1.21 [U] :957 | – | 5 names, e.g. npnG2.d.NWell, npnG2.d.N_Activ, npnG2.d.PWell_block :2552-2564 |  |
| npnG2.d1 | both | 0.9 [U] :959; 0.27 [U] :961 | – | npnG2.d1 0.9 sg13g2_maximal.drc:2567 |  |
| npnG2.d2 | KLayout only | – | – | npnG2.d2 0.9 sg13g2_maximal.drc:2570 |  |
| npnG2.e | KLayout only | – | – | npnG2.e 0.27 sg13g2_maximal.drc:2573 |  |
| Pad.a1 | both | 150 [U] :989 | – | Pad.a1 150 sg13g2_maximal.drc:2675 |  |
| Pad.aR | both | 30 [U] :988 | – | Pad.aR 30 [recommendedRules] sg13g2_maximal.drc:2670 |  |
| Pad.bR | both | 8.4 [U] :990 | – | Pad.bR 8.4 [recommendedRules] sg13g2_maximal.drc:2680 |  |
| Pad.d | both | 7.5 [U] :991 | – | Pad.d 7.5 sg13g2_maximal.drc:2685 |  |
| Pad.d1R | KLayout only | – | – | Pad.d1R 11.2 [recommendedRules] sg13g2_maximal.drc:2693 |  |
| Pad.dR | KLayout only | – | – | Pad.dR 25 [recommendedRules] sg13g2_maximal.drc:2690 |  |
| Pad.fR | KLayout only | – | 7 names, e.g. Pad.fR_M1, Pad.fR_M2, Pad.fR_M3 :57-57 | – |  |
| Pad.gR | KLayout only | – | – | Pad.gR 1.4 [recommendedRules] sg13g2_maximal.drc:2696 |  |
| Pad.i | KLayout only | – | Pad.i – [TABLES.include?('pad') \|\| BEOL & not PRECHECK_DRC] 6_9_pad.drc:69 | – |  |
| Pad.jR | KLayout only | – | – | Pad.jR – [recommendedRules] sg13g2_maximal.drc:2700 |  |
| Pad.kR | KLayout only | – | – | Pad.kR – [recommendedRules] sg13g2_maximal.drc:2704 |  |
| Pad.m | KLayout only | – | Pad.m – [TABLES.include?('pad') \|\| BEOL] 6_9_pad.drc:32 | – |  |
| Padb.a | both | 60 [U] :993; 60 [U] :994 | Padb.a 60 [TABLES.include?('solderbump') \|\| BEOL] 6_9_solderbump.drc:34 | – |  |
| Padb.b | both | 70 [U] :995 | Padb.b 70 [TABLES.include?('solderbump') \|\| BEOL] 6_9_solderbump.drc:43 | – |  |
| Padb.c | both | 10 [U] :777 | Padb.c 10 [TABLES.include?('solderbump') \|\| BEOL] 6_9_solderbump.drc:52 | – |  |
| Padb.d | both | 50 [U] :996 | Padb.d 50 [TABLES.include?('solderbump') \|\| BEOL & not PRECHECK_DRC] 6_9_solderbump.drc:72 | – |  |
| Padb.f | KLayout only | – | Padb.f – [TABLES.include?('solderbump') \|\| BEOL] 6_9_solderbump.drc:62 | – |  |
| Padc.a | both | 35 [U] :999; 45 [U] :1000 | Padc.a 35 [TABLES.include?('copperpillar') \|\| BEOL] 6_9_copperpillar.drc:34 | – |  |
| Padc.b | both: Magic prints this 40 µm pad spacing as Padc.e; in IHP's SG13G2 layout rules (Rev. 0.4) it is Padc.b, and their Padc.e is the CuPillarPad pitch, which neither tool checks | as Padc.e 40 [U] :1001 | Padc.b 40 [TABLES.include?('copperpillar') \|\| BEOL] 6_9_copperpillar.drc:43 | – |  |
| Padc.c | both | 7.5 [U] :775 | Padc.c 7.5 [TABLES.include?('copperpillar') \|\| BEOL] 6_9_copperpillar.drc:52 | – |  |
| Padc.d | both | 30 [U] :1002 | – | Padc.d 30 sg13g2_maximal.drc:2709 |  |
| Padc.f | KLayout only | – | Padc.f – [TABLES.include?('copperpillar') \|\| BEOL] 6_9_copperpillar.drc:61 | – |  |
| Pas.a | KLayout only | – | Pas.a 2.1 [TABLES.include?('passiv') \|\| BEOL] 5_27_passiv.drc:32 | – |  |
| Pas.b | KLayout only | – | Pas.b 3.5 [TABLES.include?('passiv') \|\| BEOL] 5_27_passiv.drc:39 | – |  |
| Pas.c | both | 2.1 [U] :779 | Pas.c 2.1 [TABLES.include?('passiv') \|\| BEOL & not PRECHECK_DRC] 5_27_passiv.drc:50 | – |  |
| Sdiod.a | KLayout only | – | – | Sdiod.a 0.25 sg13g2_maximal.drc:2666 |  |
| Sdiod.b | KLayout only | – | Sdiod.b 0.4 [TABLES.include?('schottkydiode') \|\| FEOL & not PRECHECK_DRC] 6_7_schottkydiode.drc:41 | – |  |
| Sdiod.c | both | 0.45 [FUR] :976 | Sdiod.c 0.45 [TABLES.include?('schottkydiode') \|\| FEOL & not PRECHECK_DRC] 6_7_schottkydiode.drc:56 | – |  |
| Sdiod.d | both | 0.3 [FUR] :971; 0.3 [FUR] :972 | Sdiod.d 0.3 [TABLES.include?('schottkydiode') \|\| FEOL & not PRECHECK_DRC] 6_7_schottkydiode.drc:66 | – |  |
| Sdiod.e | both | 1 [FUR] :973; 0.03 µm² [FUR] :974 | Sdiod.e 1 [TABLES.include?('schottkydiode') \|\| FEOL & not PRECHECK_DRC] 6_7_schottkydiode.drc:73 | – |  |
| Seal.a | both | 3.5 [U] :398; 3.5 [U] :458; 3.5 [U] :516; 3.5 [U] :574; 3.5 [U] :632; 3.5 [U] :692; 2 more | – | 9 names, e.g. Seal.a_Activ, Seal.a_Metal1, Seal.a_Metal2 :2712-2736 |  |
| Seal.b | both | 4.9 [U] :399; in (Seal.b - pSD.c1) 4.87 [U] :401 | 9 names, e.g. Seal.b_activ, Seal.b_metal1, Seal.b_metal2 :96-96 | – |  |
| Seal.c | both | 0.16 [FUR] :310 | – | Seal.c 0.16 sg13g2_maximal.drc:2740 |  |
| Seal.c1 | both: Magic checks only the minimum width of the Via1-Via4 seal rings; the maximal deck also flags rings wider than 0.19 µm | 0.19 [FUR] :476; 0.19 [FUR] :534; 0.19 [FUR] :592; 0.19 [FUR] :650 | – | Seal.c1.Via1 0.19 sg13g2_maximal.drc:2745; Seal.c1.Via2 0.19 sg13g2_maximal.drc:2750; Seal.c1.Via3 0.19 sg13g2_maximal.drc:2755; Seal.c1.Via4 0.19 sg13g2_maximal.drc:2760 |  |
| Seal.c2 | both | 0.42 [FUR] :708 | – | Seal.c2 0.42 sg13g2_maximal.drc:2765 |  |
| Seal.c3 | both | 0.9 [FUR] :743 | – | Seal.c3 0.9 sg13g2_maximal.drc:2770 |  |
| Seal.d | both: Magic checks the Activ enclosure of the EdgeSeal-Cont ring only; the maximal deck checks it for the Cont, Via1-Via4, TopVia1 and TopVia2 rings | 1.3 [FUR] :312 | – | 7 names, e.g. Seal.d.Cont, Seal.d.TopVia1, Seal.d.TopVia2 :2774-2792 |  |
| Seal.e | both | 4.2 [FUR] :983 | – | Seal.e 4.2 sg13g2_maximal.drc:2795 |  |
| Seal.f | both: Magic's statement lists pdiff and m1-m6, not m7 (TopMetal2); the maximal deck checks EdgeSeal Activ, pSD, Metal1-Metal5, TopMetal1 and TopMetal2, and pSD is not in the layout rules' Seal.f list | 1 [FUR] :984 | – | 9 names, e.g. Seal.f.Activ, Seal.f.Metal1, Seal.f.Metal2 :2798-2822 |  |
| Seal.k | KLayout only | – | Seal.k 21 [TABLES.include?('sealring') \|\| BEOL & not PRECHECK_DRC] 6_10_sealring.drc:107 | – |  |
| Seal.m | KLayout only | – | Seal.m – [TABLES.include?('sealring') \|\| BEOL & not PRECHECK_DRC] 6_10_sealring.drc:115 | – |  |
| Seal.n | KLayout only | – | Seal.n – [TABLES.include?('sealring') \|\| BEOL] 6_10_sealring.drc:80 | – |  |
| Slt.a | KLayout only | – | – | 7 names, e.g. Slt.a.M1, Slt.a.M2, Slt.a.M3 :2878-3026 |  |
| Slt.b | KLayout only | – | – | 7 names, e.g. Slt.b.M1, Slt.b.M2, Slt.b.M3 :2882-3030 |  |
| Slt.c | both | 30 [U] :457; 30 [U] :515; 30 [U] :573; 30 [U] :631; 30 [U] :729; 30 [U] :786 | – | 7 names, e.g. Slt.c.M1, Slt.c.M2, Slt.c.M3 :2888-3036 |  |
| Slt.e | KLayout only | – | – | 7 names, e.g. Slt.e.M1, Slt.e.M2, Slt.e.M3 :2891-3039 |  |
| Slt.e1_M1 | KLayout only | – | Slt.e1_M1 – [TABLES.include?('metalslits') \|\| BEOL & not PRECHECK_DRC] 7_3_metalslits.drc:37 | – |  |
| Slt.e1_M2 | KLayout only | – | Slt.e1_M2 – [TABLES.include?('metalslits') \|\| BEOL & not PRECHECK_DRC] 7_3_metalslits.drc:37 | – |  |
| Slt.e1_M3 | KLayout only | – | Slt.e1_M3 – [TABLES.include?('metalslits') \|\| BEOL & not PRECHECK_DRC] 7_3_metalslits.drc:37 | – |  |
| Slt.e1_M4 | KLayout only | – | Slt.e1_M4 – [TABLES.include?('metalslits') \|\| BEOL & not PRECHECK_DRC] 7_3_metalslits.drc:37 | – |  |
| Slt.e1_M5 | KLayout only | – | Slt.e1_M5 – [TABLES.include?('metalslits') \|\| BEOL & not PRECHECK_DRC] 7_3_metalslits.drc:37 | – |  |
| Slt.e1_TM1 | KLayout only | – | Slt.e1_TM1 – [TABLES.include?('metalslits') \|\| BEOL & not PRECHECK_DRC] 7_3_metalslits.drc:37 | – |  |
| Slt.e1_TM2 | KLayout only | – | Slt.e1_TM2 – [TABLES.include?('metalslits') \|\| BEOL & not PRECHECK_DRC] 7_3_metalslits.drc:37 | – |  |
| Slt.f | KLayout only | – | – | 7 names, e.g. Slt.f.M1, Slt.f.M2, Slt.f.M3 :2894-3042 |  |
| Slt.g | KLayout only | – | – | Slt.g.M5 0.6 sg13g2_maximal.drc:2993; Slt.g.TM1 0.6 sg13g2_maximal.drc:3020 |  |
| Slt.h1 | KLayout only | – | – | Slt.h1 0.3 sg13g2_maximal.drc:2898 |  |
| Slt.h2 | KLayout only | – | – | Slt.h2.M2 0.3 sg13g2_maximal.drc:2922; Slt.h2.M3 0.3 sg13g2_maximal.drc:2946; Slt.h2.M4 0.3 sg13g2_maximal.drc:2970; Slt.h2.M5 0.3 sg13g2_maximal.drc:2997 |  |
| Slt.h3 | KLayout only | – | – | Slt.h3 1 sg13g2_maximal.drc:3023 |  |
| Slt.h4 | KLayout only | – | – | Slt.h4 1 sg13g2_maximal.drc:3045 |  |
| TM1.a | both | 1.64 [FUR] :714 | TM1.a 1.64 [TABLES.include?('topmetal1') \|\| BEOL] 5_22_topmetal1.drc:32 | – |  |
| TM1.b | both | 1.64 [FUR] :715 | TM1.b 1.64 [TABLES.include?('topmetal1') \|\| BEOL] 5_22_topmetal1.drc:39 | – |  |
| TM1Fil.a | both | 5 [FUR] :719 | – | TM1Fil.a 5 [fillerRules] sg13g2_maximal.drc:2523 |  |
| TM1Fil.a1 | both | 10 [FUR] :720 | TM1Fil.a1 10 [TABLES.include?('topmetal1filler') \|\| BEOL & not PRECHECK_DRC] 5_23_topmetal1filler.drc:47 | – |  |
| TM1Fil.b | both | 3 [FUR] :721 | – | TM1Fil.b 3 [fillerRules] sg13g2_maximal.drc:2526 |  |
| TM1Fil.c | both | 3 [FUR] :722 | TM1Fil.c 3 [TABLES.include?('topmetal1filler') \|\| BEOL] 5_23_topmetal1filler.drc:39 | – |  |
| TM1Fil.d | both | 4.9 [FUR] :724 | – | TM1Fil.d 4.9 [fillerRules] sg13g2_maximal.drc:2529 |  |
| TM1Fil.g | Magic only | 90 [FUR] :726 | – | – |  |
| TM2.a | both | 2 [FUR] :749 | TM2.a 2 [TABLES.include?('topmetal2') \|\| BEOL] 5_25_topmetal2.drc:32 | – |  |
| TM2.b | both | 2 [FUR] :752 | TM2.b 2 [TABLES.include?('topmetal2') \|\| BEOL] 5_25_topmetal2.drc:39 | – |  |
| TM2.bR | both | – [FU] :758 | TM2.bR 5 [TABLES.include?('topmetal2') \|\| BEOL & not PRECHECK_DRC & RECOMMENDED] 5_25_topmetal2.drc:53 | – |  |
| TM2Fil.a | both | 5 [FUR] :765 | – | TM2Fil.a 5 [fillerRules] sg13g2_maximal.drc:2535 |  |
| TM2Fil.a1 | both | 10 [FUR] :766 | TM2Fil.a1 10 [TABLES.include?('topmetal2filler') \|\| BEOL & not PRECHECK_DRC] 5_26_topmetal2filler.drc:47 | – |  |
| TM2Fil.b | both | 3 [FUR] :767 | – | TM2Fil.b 3 [fillerRules] sg13g2_maximal.drc:2538 |  |
| TM2Fil.c | both | 3 [FUR] :768 | TM2Fil.c 3 [TABLES.include?('topmetal2filler') \|\| BEOL] 5_26_topmetal2filler.drc:39 | – |  |
| TM2Fil.d | both | 4.9 [FUR] :770 | – | TM2Fil.d 4.9 [fillerRules] sg13g2_maximal.drc:2541 |  |
| TM2Fil.g | Magic only | 90 [FUR] :772 | – | – |  |
| TV1.a | both | in (TV1.a + 2 * TV1.c) 0.62 [FUR] :699; in (TV1.a + 2 * MIM.d) 1.14 [FUR] :913 | TV1.a 0.42 [TABLES.include?('topvia1') \|\| BEOL] 5_21_topvia1.drc:35 | – |  |
| TV1.b | both | in (TV1.b - 2 * TV1.c) 0.22 [FUR] :701 | TV1.b 0.42 [TABLES.include?('topvia1') \|\| BEOL] 5_21_topvia1.drc:44 | – |  |
| TV1.c | folded: Magic checks it only inside a composite rule | in (TV1.a + 2 * TV1.c) 0.62 [FUR] :699; in (TV1.b - 2 * TV1.c) 0.22 [FUR] :701; in (TV1.d - TV1.c) 0.32 [FUR] :703 | TV1.c 0.1 [TABLES.include?('topvia1') \|\| BEOL & not PRECHECK_DRC] 5_21_topvia1.drc:52 | – |  |
| TV1.d | both | in (TV1.d - TV1.c) 0.32 [FUR] :703 | TV1.d 0.42 [TABLES.include?('topvia1') \|\| BEOL & not PRECHECK_DRC] 5_21_topvia1.drc:59 | – |  |
| TV2.a | both | in (TV2.a + 2 * TV2.c) 1.9 [FUR] :737 | TV2.a 0.9 [TABLES.include?('topvia2') \|\| BEOL] 5_24_topvia2.drc:35 | – |  |
| TV2.b | both | in (TV2.b - 2 * TV2.c) 0.06 [FUR] :739 | TV2.b 1.06 [TABLES.include?('topvia2') \|\| BEOL] 5_24_topvia2.drc:44 | – |  |
| TV2.c | folded: Magic checks it only inside a composite rule | in (TV2.a + 2 * TV2.c) 1.9 [FUR] :737; in (TV2.b - 2 * TV2.c) 0.06 [FUR] :739 | TV2.c 0.5 [TABLES.include?('topvia2') \|\| BEOL & not PRECHECK_DRC] 5_24_topvia2.drc:52 | – |  |
| TV2.d | KLayout only | – | TV2.d 0.5 [TABLES.include?('topvia2') \|\| BEOL & not PRECHECK_DRC] 5_24_topvia2.drc:59 | – |  |
| V2.a | both | in (V2.a + 2 * V2.c) 0.2 [FUR] :523 | V2.a 0.19 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:43 | – |  |
| V2.b | both | in (V2.b - 2 * V2.c) 0.21 [FUR] :525 | V2.b 0.22 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:52 | – |  |
| V2.b1 | KLayout only | – | – | V2.b1 0.29 sg13g2_maximal.drc:2474 |  |
| V2.c | folded: Magic checks it only inside a composite rule | in (V2.a + 2 * V2.c) 0.2 [FUR] :523; in (V2.b - 2 * V2.c) 0.21 [FUR] :525; in (V2.c1 - V2.c) 0.045 [FUR] :527; in (M3.c1 - V2.c) 0.045 [FUR] :529 | V2.c 0.005 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:61 | – |  |
| V2.c1 | both | in (V2.c1 - V2.c) 0.045 [FUR] :527 | – | V2.c1 0.05 sg13g2_maximal.drc:2481 |  |
| V3.a | both | in (V3.a + 2 * V3.c) 0.2 [FUR] :581 | V3.a 0.19 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:43 | – |  |
| V3.b | both | in (V3.b - 2 * V3.c) 0.21 [FUR] :583 | V3.b 0.22 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:52 | – |  |
| V3.b1 | KLayout only | – | – | V3.b1 0.29 sg13g2_maximal.drc:2492 |  |
| V3.c | folded: Magic checks it only inside a composite rule | in (V3.a + 2 * V3.c) 0.2 [FUR] :581; in (V3.b - 2 * V3.c) 0.21 [FUR] :583; in (V3.c1 - V3.c) 0.045 [FUR] :585; in (M4.c1 - V3.c) 0.045 [FUR] :587 | V3.c 0.005 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:61 | – |  |
| V3.c1 | both | in (V3.c1 - V3.c) 0.045 [FUR] :585 | – | V3.c1 0.05 sg13g2_maximal.drc:2499 |  |
| V4.a | both | in (V4.a + 2 * V4.c) 0.2 [FUR] :639 | V4.a 0.19 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:43 | – |  |
| V4.b | both | in (V4.b - 2 * V4.c) 0.21 [FUR] :641 | V4.b 0.22 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:52 | – |  |
| V4.b1 | KLayout only | – | – | V4.b1 0.29 sg13g2_maximal.drc:2510 |  |
| V4.c | folded: Magic checks it only inside a composite rule | in (V4.a + 2 * V4.c) 0.2 [FUR] :639; in (V4.b - 2 * V4.c) 0.21 [FUR] :641; in (V4.c1 - V4.c) 0.045 [FUR] :643; in (M5.c1 - V4.c) 0.045 [FUR] :645 | V4.c 0.005 [TABLES.include?('vian') \|\| BEOL] 5_20_vian.drc:61 | – |  |
| V4.c1 | both | in (V4.c1 - V4.c) 0.045 [FUR] :643 | – | V4.c1 0.05 sg13g2_maximal.drc:2517 |  |

## Rules only one side reported in a test

Each line gives a rule and the cases, controls left out, on which one engine reported it and the other did not. Magic's side is any of its styles; KLayout's side is the `main` and `maximal` decks of `run_drc.py`.

### Reported by Magic and not by the main and maximal decks

- `Act.c`: H_pmos_psdhalf
- `Cnt.c`: H_pmos_psdhalf
- `Cnt.f`: Cnt_j
- `Gat.a`: Cnt_j
- `M2.c`: V1_c
- `NW.d`: H_pmos_nopsd
- `pSD.e`: H_pmos_psdhalf

### Reported by KLayout and not by Magic

- `Cnt.a`: Cnt_big
- `Cnt.b1`: Cnt_b1
- `Cnt.g`: Cnt_g
- `Cnt.g1`: H_pmos_psdhalf
- `Cnt.g2`: H_pmos_psdflush
- `Cnt.h`: Cnt_h, M1_c
- `Cnt.j`: Cnt_j
- `CntB.a`: Cnt_a, Cnt_big
- `CntB.a1`: CntB_a1, Cnt_a
- `CntB.b`: CntB_b
- `CntB.b2`: CntB_b2
- `CntB.h1`: CntB_h1
- `EXTB.a`: EXTB_a
- `EXTB.b`: EXTB_b
- `forbidden.*`: forbidden
- `Gat.a1`: Gat_a1
- `Gat.a2`: Gat_a2
- `Gat.b1`: Gat_b1
- `grid.Offgrid`: offgrid
- `M1.c`: Cnt_h, M1_c
- `M1.c1`: Cnt_h, M1_c
- `M1.i`: M1_i
- `nSDB.a`: nSDB_a
- `nSDB.b`: nSDB_b
- `NW.b1`: NW_b1
- `Pin.a`: Pin_a
- `Pin.e`: Pin_e
- `pSD.a`: pSD_a
- `pSD.b`: H_nmos_psdover, pSD_b
- `pSD.c`: H_pmos_psdflush, pSD_c
- `pSD.d`: pSD_d
- `pSD.i`: H_pmos_psdflush, pSD_i_psd
- `pSD.k`: pSD_k
- `pSD.l`: pSD_l
- `Sal.a`: Sal_a
- `Sal.e`: Sal_e
- `TGO.a`: H_hvnmos_thksmall, TGO_a
- `TGO.b`: TGO_b
- `TGO.e`: TGO_e
- `TGO.f`: TGO_f
- `V1.a`: V1_a, V1_big
- `V1.b`: V1_b
- `V1.b1`: V1_b1
- `V1.c1`: V1_c
