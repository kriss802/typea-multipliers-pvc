# Vivado 2023.2: EvoApproxLib multipliers on the Zynq-7020 (Table 9)

Same flow as `../vivado_2023.2_check` (Table 4): XC7Z020-1 CLG484, out of context,
`wrap_opt.v` registers the operands, the 16-bit product is registered by `D_FF.v`,
10 ns clock, 25 % default toggle rate, `report_power` of the multiplier instance `u`.

- `run_check.tcl`: X1 (`X1orig/m.v`) and the Exact-compressor design (`AAorig/m.v`).
  They reproduce Table 4 exactly: 87 LUTs / 1256.9 uW and 97 LUTs / 1653.1 uW.
- `run_evoapprox.tcl`: the seven EvoApproxLib designs of Table 9. Each `<name>/top.v`
  puts the library's combinational `mul8u_<name>` (MIT licence, EvoApproxLib) before
  the same output register.

| Design | LUTs | Multiplier power (mW) |
|---|---|---|
| mul8u_Y48 | 79 | 1.522 |
| mul8u_LM7 | 79 | 1.508 |
| mul8u_150Q | 71 | 1.399 |
| mul8u_2AC | 72 | 1.388 |
| mul8u_185Q | 61 | 1.237 |
| mul8u_FTA | 34 | 0.492 |
| mul8u_13QR | 6 | 0.133 |

Run: `vivado -mode batch -source run_evoapprox.tcl` (and `run_check.tcl`).
