#!/usr/bin/env bash
set -euo pipefail

CORNER="${1:-nom_tt_025C_1v80}"
RUN="${2:-runs/RUN_2026-12-31_15-51-15}"
PDK_VERILOG="/home/surya/.ciel/ciel/sky130/versions/18519922fbe66f4bb44388c662ab9bb1daa19f53/sky130A/libs.ref/sky130_fd_sc_hd/verilog"
LOCAL_CELLS="sim/sky130_fd_sc_hd_sdf.v"
NETLIST="$RUN/final/nl/counter_4bit.nl.v"
SDF_FILE="$RUN/final/sdf/$CORNER/counter_4bit__${CORNER}.sdf"

for f in "$PDK_VERILOG/primitives.v" "$LOCAL_CELLS" "$NETLIST" "$SDF_FILE" "tb/tb_counter_4bit_gls.v"; do
    if [ ! -f "$f" ]; then
        echo "ERROR: Missing required file: $f" >&2
        exit 1
    fi
done

case "$CORNER" in
    max_*) TFLAG="-Tmax" ;;
    min_*) TFLAG="-Tmin" ;;
    *)     TFLAG="-Ttyp" ;;
esac

cat << SDFEOF > sim/sdf_bind.v
\`timescale 1ns/1ps
module sdf_bind;
    initial begin
        \$display("Annotating SDF: $SDF_FILE");
        \$sdf_annotate("$SDF_FILE", tb_counter_4bit_gls.dut);
    end
endmodule
SDFEOF

echo "=== Running SDF GLS: $CORNER ==="
if ! iverilog -g2012 -gspecify "$TFLAG" \
    -o sim/tb_counter_4bit_sdf.vvp \
    "$PDK_VERILOG/primitives.v" \
    "$LOCAL_CELLS" \
    "$NETLIST" \
    tb/tb_counter_4bit_gls.v \
    sim/sdf_bind.v 2> "sim/iverilog_${CORNER}.err"; then
    echo "Compile failed; non-delayed-signal messages:" >&2
    grep -vi "will not be driven" "sim/iverilog_${CORNER}.err" | head -n 30 >&2 || true
    exit 1
fi

OTHER_WARNS=$(grep -vi "will not be driven" "sim/iverilog_${CORNER}.err" || true)
if [ -n "$OTHER_WARNS" ]; then
    echo "Compiler messages (excluding 'will not be driven'):"
    echo "$OTHER_WARNS" | head -n 20
fi

vvp sim/tb_counter_4bit_sdf.vvp | tee "sim/sdf_${CORNER}.log"
cp sim/counter_4bit_gls.vcd "sim/counter_4bit_gls_${CORNER}.vcd"

python3 - "sim/counter_4bit_gls_${CORNER}.vcd" << 'PYEOF'
import sys

path = sys.argv[1]
scope = []
clk_id = None
cnt_id = None
in_defs = True
t = 0
prev_clk = None
clk_rise = None
cur_cnt = None
last_change_t = None
first_delta = min_delta = max_delta = None
transitions = 0

def flush_cycle():
    global first_delta, min_delta, max_delta, transitions
    if clk_rise is not None and last_change_t is not None:
        d = last_change_t - clk_rise
        if first_delta is None:
            first_delta = d
        min_delta = d if min_delta is None else min(min_delta, d)
        max_delta = d if max_delta is None else max(max_delta, d)
        transitions += 1

with open(path) as f:
    for raw in f:
        line = raw.strip()
        if not line:
            continue
        if in_defs:
            if line.startswith("$scope "):
                parts = line.split()
                if len(parts) >= 3:
                    scope.append(parts[2])
            elif line.startswith("$upscope"):
                if scope:
                    scope.pop()
            elif line.startswith("$var ") and scope == ["tb_counter_4bit_gls"]:
                parts = line.split()
                if len(parts) >= 5:
                    if parts[4] == "clk":
                        clk_id = parts[3]
                    elif parts[4] == "count":
                        cnt_id = parts[3]
            elif line.startswith("$enddefinitions"):
                in_defs = False
        else:
            if line.startswith("#"):
                t = int(line[1:])
            elif clk_id and line.endswith(clk_id) and len(line) == 1 + len(clk_id) and line[0] in "01xXzZ":
                val = line[0]
                if val == "1" and prev_clk != "1":
                    flush_cycle()
                    clk_rise = t
                    last_change_t = None
                prev_clk = val
            elif cnt_id and line.startswith("b") and line.endswith(" " + cnt_id):
                val = line.split()[0]
                if val != cur_cnt:
                    if clk_rise is not None and 0 <= (t - clk_rise) < 10000:
                        last_change_t = t
                    cur_cnt = val

flush_cycle()
if transitions == 0:
    print("VCD delay check: no clk->count transitions found.")
else:
    print(f"VCD clk->count settling delay ({transitions} updates): first={first_delta} ps, min={min_delta} ps, max={max_delta} ps")
PYEOF
