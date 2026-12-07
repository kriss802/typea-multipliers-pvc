# Type-A approximate compressor multipliers in a PVC detector

Code and results for: K. Saladi and Leela Kumari B, *Where approximate multipliers pay in a PVC detector: Type-A compressor multipliers synthesised with Cadence Genus at 45 nm, an RTL-exact inter-patient audit, and a real-time AI framework with the multiplier in every product* (submitted).

| Folder | Contents | Paper |
|---|---|---|
| `01_RTL_and_Verification/rtl/multipliers/` | Verilog of the five 8×8 multipliers (Exact LUT, Exact-compressor, X1, X2, X3) | Sec. 3 |
| `01_RTL_and_Verification/verification/` | Exhaustive testbench (all 65,536 operand pairs) and recorded results | Table 1 |
| `01_RTL_and_Verification/scripts/vivado/` | Vivado batch scripts and out-of-context wrappers (Zynq-7020) | Table 3 |
| `01_RTL_and_Verification/rtl/bcnn_classifier/` | The synthesised Sobel–BCNN classifier in five builds, with its testbench image | Sec. 5 |
| `02_RealTime_PVC_Framework/` | RT-PVC: streaming QRS detector, causal features, int8 1-D CNN, bit-exact multiplier models (incl. VK, PAC1, PAC2), trained model, thresholds and results | Sec. 7, Table 6 |
| `03_Genus_45nm/<design>/` | Cadence Genus 21.14 scripts (`run.tcl`, LEF-footprint area), SDC, RTL and reports for each multiplier | Table 2 |

The Cadence gsclib045 library and LEF files are licensed and not included; set `LIB_PATH`/`LEF_FILE` in `run.tcl` to your installation.
MIT-BIH and INCART are available from PhysioNet (https://physionet.org) and are not included.

Quick start:
```
cd 01_RTL_and_Verification
iverilog -o sim.vvp verification/tb_equiv.v rtl/multipliers/X1/*.v && vvp sim.vvp
cd ../02_RealTime_PVC_Framework
python tests/test_framework.py
python scripts/run_realtime.py --dataset mitdb      # needs MITDB_DIR
```
