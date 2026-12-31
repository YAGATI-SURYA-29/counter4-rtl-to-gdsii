#!/usr/bin/env bash
set -euo pipefail
mkdir -p sim
iverilog -g2001 -Wall -o sim/tb_counter_4bit.vvp rtl/counter_4bit.v tb/tb_counter_4bit.v
vvp sim/tb_counter_4bit.vvp
