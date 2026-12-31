# counter_4bit — SKY130A RTL-to-GDSII & Gate-Level Verification

End-to-end ASIC flow and post-layout verification of a 4-bit synchronous counter (`counter_4bit`) on **SKY130A** (`sky130_fd_sc_hd`) at **50 MHz** (20 ns period).

- **Ports:** `clk`, `rst_n` (active-low sync reset, overrides `en`), `en`, `count[3:0]`
- **Tools:** LibreLane (Classic flow), OpenROAD / OpenSTA, KLayout, Icarus Verilog 11.0, GTKWave
- **Run:** `runs/RUN_2026-12-31_15-51-15` — `81/81` stages, `0` signoff violations (STA: `+13.96 ns` setup WS, `+0.115 ns` hold WS)

## Post-Layout Gate-Level Simulation

1. **Functional GLS (`-DFUNCTIONAL -DUNIT_DELAY='#1'`):**
   `./scripts/run_gls.sh` → **PASS (0 errors)** (`sim/counter_4bit_gls_func.vcd`)
2. **SDF Delay-Annotated GLS (53 `IOPATH` entries, PDK untouched):**
   `python3 scripts/patch_sky130_dfxtp_sdf.py` then `./scripts/run_gls_sdf.sh <corner>`

| Corner | Conditions | Initial (`x->0`) | Min | Max | Errors |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `min_ff_n40C_1v95` | Min RC, FF, -40 C, 1.95 V | 536 ps | 497 ps | 625 ps | 0 |
| `nom_tt_025C_1v80` | Nom RC, TT, 25 C, 1.80 V | 813 ps | 754 ps | 953 ps | 0 |
| `max_ss_100C_1v60` | Max RC, SS, 100 C, 1.60 V | 1556 ps | 1438 ps | 1785 ps | 0 |

**Timing-check caveat:** `iverilog 11.0` does not support `$setuphold`/`$recrem`/`$width`, leaving `D_delayed`/`CLK_delayed` undriven in `dfxtp_1`. `scripts/patch_sky130_dfxtp_sdf.py` bypasses those wires in a local `sim/` copy (and sets `notifier = 1'b0`) solely to simulate SDF `IOPATH`/`INTERCONNECT` delays; **OpenROAD/OpenSTA** remains the authoritative timing signoff.

## Layout

![counter_4bit GDS layout](reports/counter_4bit.png)
