# SAP-1 8-bit CPU in Verilog

An 8-bit SAP-1 (Simple As Possible) CPU implemented in Verilog HDL, verified with Icarus Verilog and GTKWave, and implemented through bitstream generation for Digilent Basys 3 (`xc7a35tcpg236-1`) in AMD Vivado 2026.1.

## Architecture

![architecture](Diagram/Diagram.png)

Single shared 8-bit bus connecting the PC, MAR, 16×8 RAM, IR, A/B registers, ALU, and Output Register under a 6-state control FSM (`T1`–`T6`).

## Modules

| Module | File | Description |
|--------|------|-------------|
| ALU | `src/ALU.v` | Combinational 8-bit `ADD` and `SUB` |
| Accumulator / B Register | `src/Register.v` | 8-bit synchronous-reset loadable registers |
| Program Counter | `src/PC.v` | 4-bit PC with synchronous reset and increment |
| MAR | `src/MAR.v` | 4-bit Memory Address Register |
| RAM | `src/RAM.v` | 16×8 initialized program/data memory |
| IR | `src/IR.v` | 8-bit Instruction Register (opcode + operand) |
| Output Register | `src/OR.v` | 8-bit output register driving LEDs `LD0–LD7` |
| Control Unit | `src/CU.v` | 6-state FSM (`T1`–`T6`) generating bus/load controls |
| Top Level | `src/SAP-1.v` | Core `sap1` integration used for simulation and Basys 3 |
| Tang Nano 9K Wrapper | `src/SAP-1 Tangnano9k.v` | Alternate board wrapper with 1 Hz clock divider |

## ISA

| Instruction | Opcode | Hex | Operation |
|-------------|--------|-----|-----------|
| `LDA x` | `0000` | `0x` | `A <- RAM[x]` |
| `ADD x` | `0001` | `1x` | `A <- A + RAM[x]` |
| `SUB x` | `0010` | `2x` | `A <- A - RAM[x]` |
| `OUT` | `1110` | `Ex` | `Output <- A` |
| `HLT` | `1111` | `Fx` | Stop CPU |

## Simulation Result

![Simulation Result](waveform/waveform.png)

Program loaded in `src/RAM.v`: `LDA 15`, `ADD 14`, `OUT`, `HLT` → `3 + 5 = 8`.

```bash
iverilog -o sap1 testbench/testbench.v src/SAP-1.v \
  src/ALU.v src/PC.v src/MAR.v src/RAM.v \
  src/IR.v src/Register.v src/OR.v src/CU.v
vvp sap1
gtkwave sap1.vcd
```

## Basys 3 FPGA Implementation (Vivado 2026.1)

Full non-project batch flow (`synth_design → opt_design → place_design → route_design → write_bitstream`) targeting Digilent Basys 3 (`xc7a35tcpg236-1`) with XDC pin constraints (`W5` 100 MHz `clk`, `U18` `BTNC` `rst`, `LD0–LD7` `out[7:0]`):

```bash
vivado -mode batch -nojournal -source vivado/build_basys3.tcl
```

Outputs are written to `vivado/build/` (`sap1_basys3.bit`, `sap1_routed.dcp`). Checked-in routed reports live in [vivado/reports/](vivado/reports/).

| Metric | Value |
|--------|------:|
| Target Device | `xc7a35tcpg236-1` (Basys 3) |
| Slice LUTs | 45 / 20,800 (0.22%) |
| Slice Flip-Flops | 42 / 41,600 (0.10%) |
| Slices | 14 / 8,150 (0.17%) |
| Latches | 0 |
| Block RAM / DSPs | 0 / 0 |
| DRC Violations | 0 |
| WNS @ 100 MHz | +3.384 ns (TNS = 0.000 ns, 0/78 failing) |
| WHS / WPWS | +0.288 ns / +4.500 ns |
| Post-Route $F_{\max}$ | ~151.1 MHz |
| Total On-Chip Power (est.) | 0.073 W (0.002 W dynamic, 0.072 W static) |

### Known Warnings
- `Synth 8-689`: `sub` is declared 8-bit in `src/ALU.v` while connected to a 1-bit wire in `src/SAP-1.v:44`.
- `Synth 8-7129`: `clk` port in `src/RAM.v` is unused (asynchronous read-only initialized memory).

## Next Steps
- Clean up the two minor synthesis warnings (`ALU.v` `sub` port width, unused `ram.clk`).
- Add a clock divider option in the Basys 3 wrapper to step instructions visibly on hardware.
- Add a minimal Python assembler for custom programs.

## Reference
- Malvino & Brown, *Digital Computer Electronics* (SAP-1 architecture)
- Harris & Harris, *Digital Design and Computer Architecture*
- Ben Eater 8-bit CPU series
