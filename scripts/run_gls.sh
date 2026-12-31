#!/usr/bin/env bash
set -euo pipefail

RUN="${1:-runs/RUN_2026-12-31_15-51-15}"
PDK_VERILOG="/home/surya/.ciel/ciel/sky130/versions/18519922fbe66f4bb44388c662ab9bb1daa19f53/sky130A/libs.ref/sky130_fd_sc_hd/verilog"
NETLIST="$RUN/final/nl/counter_4bit.nl.v"

for f in "$PDK_VERILOG/primitives.v" "$PDK_VERILOG/sky130_fd_sc_hd.v" "$NETLIST"; do
    if [ ! -f "$f" ]; then
        echo "ERROR: Missing required file: $f" >&2
        exit 1
    fi
done

mkdir -p sim
iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY='#1' \
    -o sim/tb_counter_4bit_gls.vvp \
    "$PDK_VERILOG/primitives.v" \
    "$PDK_VERILOG/sky130_fd_sc_hd.v" \
    "$NETLIST" \
    tb/tb_counter_4bit_gls.v

vvp sim/tb_counter_4bit_gls.vvp
