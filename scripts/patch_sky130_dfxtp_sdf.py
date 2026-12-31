#!/usr/bin/env python3
import os, re, sys

DEFAULT_SRC = "/home/surya/.ciel/ciel/sky130/versions/18519922fbe66f4bb44388c662ab9bb1daa19f53/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v"
src = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("PDK_SKY130_VERILOG", DEFAULT_SRC)
dst = sys.argv[2] if len(sys.argv) > 2 else "sim/sky130_fd_sc_hd_sdf.v"

text = open(src).read()
n_blk = 0
def patch(m):
    global n_blk
    b = m.group(0)
    if "D_delayed" not in b or "CLK_delayed" not in b: return b
    b, n1 = re.subn(r'(\bwire\s+D_delayed\s*;)', r'\1 assign D_delayed = D;', b)
    b, n2 = re.subn(r'(\bwire\s+CLK_delayed\s*;)', r'\1 assign CLK_delayed = CLK;', b)
    b, _  = re.subn(r'(\breg\s+notifier\s*;)', r"\1 initial notifier = 1'b0;", b)
    if n1 and n2: n_blk += 1
    return b

out = re.sub(r'module\s+sky130_fd_sc_hd__dfxtp_1\b.*?endmodule', patch, text, flags=re.DOTALL)
if n_blk == 0: raise SystemExit("ERROR: no dfxtp_1 block patched")
os.makedirs(os.path.dirname(dst) or ".", exist_ok=True)
open(dst, "w").write(out)
print(f"Wrote {dst} ({n_blk} block(s) patched; PDK untouched).")
