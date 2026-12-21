#!/usr/bin/env python3

import sys
from PIL import Image, ImageOps

src, out = sys.argv[1], sys.argv[2]
W, H = 320, 240
img = ImageOps.pad(Image.open(src).convert("RGB"), (W, H), color=(0, 0, 0))
px = img.load()
c = lambda v: max(0, min(255, round(v)))

def ycc(r, g, b):
    return (16 + (46.559*r + 156.629*g + 15.812*b) / 255,
            128 + (-25.664*r - 86.336*g + 112.0*b) / 255,
            128 + (112.0*r - 101.730*g - 10.270*b) / 255)

words = []
for y in range(H):
    for x in range(0, W, 2):
        y0, cb0, cr0 = ycc(*px[x, y])
        y1, cb1, cr1 = ycc(*px[x + 1, y])
        words.append(f"{c(y1):02X}{c((cr0+cr1)/2):02X}{c(y0):02X}{c((cb0+cb1)/2):02X}")

open(out + ".mem", "w").write("\n".join(words) + "\n")
open(out + ".coe", "w").write("memory_initialization_radix=16;\nmemory_initialization_vector=\n"
                              + ",\n".join(words) + ";\n")
