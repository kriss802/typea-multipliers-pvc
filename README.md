# Type-A approximate compressor multipliers in a PVC detector

Code and results for: K. Saladi and Leela Kumari B, *Inter-Patient Evaluation of Never-Overestimating Approximate 4:2 Compressor Multipliers in an 8-bit CNN for Premature Ventricular Contraction Detection* (submitted).

| Folder | Contents | Paper |
|---|---|---|
| `01_RTL_and_Verification/rtl/multipliers/` | Verilog of the 8×8 multipliers: Exact LUT, Exact-compressor, X1, X2, X3, and the re-implemented published compressors VK, PAC1, PAC2 | Sec. 3, Sec. 4.3 |
| `01_RTL_and_Verification/verification/` | Exhaustive testbench (all 65,536 operand pairs) and recorded results | Table 1 |
| `01_RTL_and_Verification/scripts/vivado/` | Vivado batch scripts and out-of-context wrappers (Zynq-7020) | Tables 3, 4 |
| `01_RTL_and_Verification/vivado_2023.2_check/` | Re-run of all seven designs in Vivado 2023.2 (reports and script); the paper's tables used Vivado 2022.2 | Tables 3, 4 |
| `01_RTL_and_Verification/vivado_2023.2_evoapprox/` | EvoApproxLib multipliers in the same Vivado 2023.2 flow, with an X1/Exact reproduction check | Table 9 |
| `01_RTL_and_Verification/rtl/bcnn_classifier/` | The synthesised binarised-CNN classifier with its Scharr-kernel edge-detection stage (module `Sobel_Hardware_machine`), in five builds, with its testbench image | Sec. 6 |
| `02_RealTime_PVC_Framework/` | RT-PVC: streaming QRS detector, causal features, int8 1-D CNN, bit-exact multiplier models (incl. VK, PAC1, PAC2), trained model, thresholds and results | Sec. 5, Tables 6–8 |
| `03_Genus_45nm/<design>/` | Cadence Genus 21.14 scripts (`run.tcl`, LEF-footprint area), SDC, RTL and reports for each multiplier | Table 2 |
| `04_Open_Source_Flow_and_Analysis/` | Open-source 45 nm flow (Yosys/ABC, Nangate 45 nm, Liberty-table power), workload-operand power, the a × b and EvoApproxLib baselines, and the scripts behind Tables 7–9 (see its README) | Sec. 4.2, 5.3, 5.4; Tables 7–9 |

The Cadence gsclib045 library and LEF files are licensed and not included; set `LIB_PATH`/`LEF_FILE` in `run.tcl` to your installation.
MIT-BIH and INCART are available from PhysioNet (https://physionet.org) and are not included.
EvoApproxLib circuits (MIT licence) are downloaded by `04_Open_Source_Flow_and_Analysis/flow/fetch_evoapprox.sh`.

Quick start:
```
cd 01_RTL_and_Verification
iverilog -o sim.vvp verification/tb_equiv.v rtl/multipliers/X1/*.v && vvp sim.vvp
cd ../02_RealTime_PVC_Framework
python tests/test_framework.py
python scripts/run_realtime.py --dataset mitdb      # needs MITDB_DIR
```
