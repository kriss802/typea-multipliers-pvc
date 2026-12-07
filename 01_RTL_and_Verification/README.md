# RTL for "LUT-oriented Type-A approximate 4:2 compressors with one-sided error for 8×8 multipliers: FPGA and 45 nm evaluation with an ECG case study"

This repository holds the Verilog sources of the multipliers and of the BCNN ECG classifier evaluated in the paper (K. Saladi and Leela Kumari B, manuscript submitted to *IEEE Access*).

## Layout

| Folder | Contents | Paper |
|---|---|---|
| `rtl/multipliers/<design>/` | Stand-alone 8×8 multipliers with a registered 16-bit product | Sections III, VI-A–VI-C; Tables II–V |
| `rtl/bcnn_classifier/<design>/` | Complete BCNN classifier (Sobel stage, max-pooling cascade, Dense-1, Dense-2), with the testbench image | Sections IV, VI-E–VI-G; Table IX |
| `verification/` | Exhaustive testbench (`tb_equiv.v`, all 65,536 operand pairs) and its results | Section III-C; Table III |
| `scripts/vivado/` | Vivado 2022.2 batch scripts and out-of-context wrappers for XC7Z020-1 | Section V |

### Designs
| Folder | Name in the paper | Multiplier top module | Stage-1 compressor |
|---|---|---|---|
| `exact_lut_fa_ha` | Exact LUT | `Exact_LUT_AA_Multiplier` | none (Type-A full and half adders only) |
| `exact_compressor` | Exact-compressor | `Optimized_LUT_Apx_Comp_Multiplier` | `Type_A_Compressor` (exact) |
| `X1`, `X2`, `X3` | X1, X2, X3 | `Optimized_LUT_Apx_Comp_Multiplier` | `Type_A_Compressor_x1/x2/x3` |

Ports: `clk`, `reset` (active low), operands `d_a`, `d_b` (`data_a`, `data_b` for the Exact LUT design), product `product_s`. The classifier top module is `Binarized_CNN_ECG_Classifier`.

## Exhaustive verification (Table III)

```
iverilog -o sim.vvp -DEXACT verification/tb_equiv.v rtl/multipliers/exact_lut_fa_ha/*.v   # Exact LUT
iverilog -o sim.vvp verification/tb_equiv.v rtl/multipliers/X1/*.v                        # X1 (likewise X2, X3, exact_compressor)
vvp sim.vvp      # writes out.txt: "a b product" for every operand pair
```

`verification/equivalence_results.json` gives the recorded results. Both exact designs equal `a*b` on all 65,536 pairs.

| Design | ER | NMED | Max ED | Bias |
|---|---|---|---|---|
| X1 | 30.86% | 4.05×10⁻³ | 4216 | −263.5 |
| X2 | 8.81% | 1.01×10⁻³ | 4216 | −65.875 |
| X3 | 2.30% | 2.53×10⁻⁴ | 4216 | −16.47 |

## FPGA implementation (Table II, Appendix B)

```
cd scripts/vivado
vivado -mode batch -source run_mult2.tcl -tclargs X1     # EXACT | AA | X1 | X2 | X3  (AA = exact-compressor)
vivado -mode batch -source power_uw.tcl                  # after all five runs
vivado -mode batch -source run_dense.tcl                 # original Dense-1/Dense-2 stage, out of context
```

## Xilinx IP not included

The classifier uses Xilinx memory and FIFO cores. Their generated files are Xilinx-licensed, so they are not redistributed here. To build or simulate the classifier, generate them in Vivado with the names and settings below:

| Instance module | Core | Configuration |
|---|---|---|
| `blk_mem_65kx8` | Block Memory Generator | Simple dual port, 65,536 × 8, no init file |
| `dist_mem_16kx8`, `dist_mem_4kx8`, `dist_mem_2kx8`, `dist_mem_256x8`, `dist_mem_64x8`, `dist_mem_16x8` | Distributed Memory Generator | Simple dual-port RAM, depth 16,384 / 4,096 / 1,024 / 256 / 64 / 16, width 8, registered output `qdpo` (`qdpo_clk`) |
| `fifo_generator_256x8` | FIFO Generator | Common clock, 8 bits wide, write depth 512, first-word fall-through off, `data_count` output |

Note that `dist_mem_2kx8` has depth 1,024, despite its name.

## Not in this repository
- **The Yosys/OpenSTA and Cadence Genus 45 nm scripts (Tables IV–V).** These use the same multiplier RTL.
- **The re-implemented VK, PAC1 and PAC2 compressors (Section VI-D, Table VI; their error models are in 02_RealTime_PVC_Framework/rtpvc/multipliers.py).**
- **The RR-feature decision stage and the integrated classifier (Sections VI-H–VI-I).**
- **The Python models.**

These will be added in a later release.
