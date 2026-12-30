#!/usr/bin/env python3
"""Generate five column-interleaved 32-bit memory banks for the image ROM.

Example:
python rom/make_image_banks.py --input input_padded_ch0.txt --width 32 --height 32

When changing dimensions, also regenerate matching golden convolution results.
"""
import argparse
from pathlib import Path

ap=argparse.ArgumentParser()
ap.add_argument('--input',required=True,type=Path)
ap.add_argument('--output-dir',default='rom',type=Path)
ap.add_argument('--width',type=int,default=32)
ap.add_argument('--height',type=int,default=32)
args=ap.parse_args()
if args.width<5 or args.height<5:
    raise ValueError('Image width and height must both be at least 5')
lines=[x.strip() for x in args.input.read_text().splitlines() if x.strip()]
if len(lines)!=args.width*args.height:
    raise ValueError(f'Expected {args.width*args.height} pixels, got {len(lines)}')
values=[]
for line in lines:
    if len(line)==32 and set(line)<={'0','1'}:
        v=int(line,2)
    else:
        v=int(line,16)
    if not 0<=v<1<<32:
        raise ValueError(f'Invalid 32-bit pixel {line}')
    values.append(v)
args.output_dir.mkdir(parents=True,exist_ok=True)
words_per_row=(args.width+4)//5
for bank in range(5):
    words=[values[r*args.width+5*q+bank] if 5*q+bank<args.width else 0
           for r in range(args.height) for q in range(words_per_row)]
    (args.output_dir/f'image_bank{bank}.mem').write_text(''.join(f'{v:08X}\n' for v in words))
print(f'Generated five banks, {args.height*words_per_row} words per bank, for {args.width}x{args.height} image')
