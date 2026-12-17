# Open-source 45 nm flow, workload analysis and baselines (Tables 7–9)

Copy this folder into the repository root next to `02_RealTime_PVC_Framework/`. Scripts find RT-PVC at `../../02_RealTime_PVC_Framework` (override with the `RTPVC` environment variable). MIT-BIH and INCART are read through RT-PVC (`MITDB_DIR`, `INCART_DIR`).

| Folder | Contents | Paper |
|---|---|---|
| `rtl/` | Netlist sources of all eight designs (AA = Exact-compressor, X1–X3, VK, PAC1, PAC2, Exact LUT) and `Star.v`, the tool-synthesised `a * b` baseline | Tables 3, 8, 9 |
| `flow/` | Yosys/ABC synthesis (`synth.py`), Liberty reader and NLDM timing/power engine (`liberty.py`, `sta_power.py`), power on operand sequences (`power.py`, `p2.py`, `p3.py`, `power_ab.py`), CNN operand extraction (`ops_gen.py`) and the EvoApproxLib comparison (`fetch_evoapprox.sh`, `evo_synth.py`, `evo_power.py`, `evo_app.py`, `evo_ana.py`) | Tables 3, 8, 9 |
| `rtpvc_analysis/` | Scores of every DS2/INCART beat (`scores.py`), paired record bootstrap (`ana.py`), threshold neighbourhood (`near.py`), CNN operands (`ops.py`, `ops_big.py`), figures (`figs.py`) | Tables 7–8, Fig. 5 |
| `results/` | All outputs: `ana.json`, `power*.json`, `ops_big.json`, `near.json`, per-beat scores (`ds2.npz`, `incart.npz`), Table 9 results (`power_ab.json`, `evo_*.json`, `evo_*_scores.npz`) | |
| `netlists/` | Yosys 0.71 mapped netlists, scripts and logs of the nine designs in Table 9 | Table 9 |

## Table 4 hardware columns and Fig. 3
`python table4_fig3.py` (run in this folder) reads the Vivado 2023.2 reports in `../01_RTL_and_Verification/vivado_2023.2_check/` and `results/power_shuf.json`, and writes `results/table4_values.json` and `results/Figure_3.png`.

## Checks added after review
- `rtpvc_analysis/ana_incart_patient.py` (run in `results/`, argument: INCART folder): INCART paired bootstrap with the 32 patients, not the 75 records, as the resampled unit, grouped by the `# patient N` field of each PhysioNet header -> `results/ana_incart_patient.json` (Section 5.2).
- `flow/power_perbeat.py` (run in `flow/` after `power_ab.py`): power of each of the 22 DS2 beats separately and the beat-to-beat spread of each saving -> `results/power_perbeat.json` (Section 5.3).
- `block_diagrams.py`: Figs. 1 and 4 as black-on-white block diagrams -> `figures/`.

## Requirements
`pip install yowasp-yosys numpy wfdb` and the Nangate 45 nm Open Cell Library (typical corner) from OpenROAD-flow-scripts, copied to `flow/ng45.lib`. The library and the EvoApproxLib circuits are not redistributed here.

## Table 9 (run inside `flow/`)
```
python synth.py                      # a*b and the eight designs, Yosys 0.71 + ABC
python ops_gen.py                    # CNN operand sequences of 22 DS2 beats -> ops.npz
python power_ab.py                   # area, path, power on four operand orders -> power_ab.json
sh fetch_evoapprox.sh                # EvoApproxLib Pareto multipliers (MIT licence)
python evo_synth.py && python evo_power.py   # checks each netlist against the published MAE/WCE
python evo_app.py                    # DS1 thresholds, DS2 and INCART scores (about 1 h)
python evo_ana.py ds2 && python evo_ana.py incart
```
`evo_ana.py` reads `../results/ds2.npz` and `../results/incart.npz` from `rtpvc_analysis/scores.py`.

## Notes
- Power is a zero-delay calculation (no glitches) in our own engine, not a sign-off tool; it is an open-source cross-check, not a Genus result.
- Areas from Yosys 0.71 differ by 1–2 % from the earlier Yosys 0.70 run used for Table 3.
- AA in file names is the Exact-compressor design.
