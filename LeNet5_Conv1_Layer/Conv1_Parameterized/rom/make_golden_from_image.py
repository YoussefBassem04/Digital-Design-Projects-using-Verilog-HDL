#!/usr/bin/env python3
"""Independent integer Q12.20 reference for 5x5 Conv1 across six channels.

Input must be one 32-bit binary or 8-digit hex pixel per line, row major.
Original quantized weights/biases must be in reference/ as supplied by quantizer.
"""
from pathlib import Path
import argparse

ap=argparse.ArgumentParser()
ap.add_argument('--input',required=True,type=Path)
ap.add_argument('--width',type=int,default=32)
ap.add_argument('--height',type=int,default=32)
ap.add_argument('--channels',type=int,default=6)
ap.add_argument('--weights-dir',default='reference',type=Path)
ap.add_argument('--output-dir',default='vectors',type=Path)
a=ap.parse_args()
assert a.width>=5 and a.height>=5 and 1<=a.channels<=6

def words(path):
    text=[l.strip() for l in path.read_text().splitlines() if l.strip()]
    values=[]
    for s in text:
        v=int(s,2) if len(s)==32 and set(s)<={'0','1'} else int(s,16)
        assert 0<=v<2**32
        values.append(v-2**32 if v>=2**31 else v)
    return values

def rounded_q(raw):
    # Equivalent to round-to-nearest-even on raw / 2^20, including negatives.
    floor=raw//(1<<20)
    remainder=raw-(floor<<20)
    rounded=floor+int(remainder>(1<<19) or (remainder==(1<<19) and floor&1))
    return min((1<<31)-1,max(-(1<<31),rounded))

image=words(a.input)
if len(image)!=a.width*a.height:
    raise ValueError(f'Expected {a.width*a.height} pixels; got {len(image)}')
biases=words(a.weights_dir/'model.0.bias.txt')
a.output_dir.mkdir(parents=True,exist_ok=True)
for c in range(a.channels):
    w=words(a.weights_dir/f'model.0.weight_ch{c}.txt')
    assert len(w)==25
    raw_results=[]
    quant_results=[]
    for r in range(a.height-4):
        for col in range(a.width-4):
            raw=sum(image[(r+kr)*a.width+col+kc]*w[kr*5+kc]
                    for kr in range(5) for kc in range(5))
            q=rounded_q(raw+(biases[c]<<20))
            # Verify raw is representable in 48-bit signed output as design assumes.
            if not -(1<<47)<=raw<(1<<47):
                raise ValueError('Raw accumulator exceeds 48-bit signed range')
            raw_results.append(raw)
            quant_results.append(q)
    (a.output_dir/f'conv_raw_ch{c}_48b.mem').write_text(''.join(f'{n&((1<<48)-1):012X}\n' for n in raw_results))
    (a.output_dir/f'conv_biased_ch{c}_32b.mem').write_text(''.join(f'{n&0xffffffff:08X}\n' for n in quant_results))
    print(f'Channel {c}: {len(quant_results)} results')
