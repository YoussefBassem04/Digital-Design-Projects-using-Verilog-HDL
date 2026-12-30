#!/usr/bin/env python3
"""Generate banked ROM for an actual quantizer 32x32 padded image.
Run from project root. Supply input_padded_ch0.txt from quantize_lenet.py.
Also manually copy the six python_goldens/conv_biased_ch*.mem to vectors/.
"""
import argparse
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("image", help="Path to quantizer input_padded_ch0.txt (1024 binary values)")
a=p.parse_args()
words=[x.strip() for x in Path(a.image).read_text().splitlines() if x.strip()]
assert len(words)==1024 and all(len(x)==32 and set(x)<={"0","1"} for x in words)
root=Path(__file__).resolve().parents[1]
for bank in range(5):
    vals=[]
    for row in range(32):
        for slot in range(7):
            col=bank+5*slot
            vals.append(f"{int(words[row*32+col],2):08X}" if col<32 else "00000000")
    for folder in (root,root/"rom"):
        (folder/f"image_bank{bank}.mem").write_text("\n".join(vals)+"\n")
(root/"vectors/image_q32_1024.mem").write_text("\n".join(f"{int(x,2):08X}" for x in words)+"\n")
print("Updated 5 image bank files in project root and rom/, and vectors/image_q32_1024.mem")
print("Next: copy the six files from python_goldens/ to vectors/ before running the testbench")
