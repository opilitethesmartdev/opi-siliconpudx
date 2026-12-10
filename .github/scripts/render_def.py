#!/usr/bin/env python3
"""Render an OpenROAD DEF die and any placed SRAM macros without a GUI."""
import re
import sys
from pathlib import Path

def fail(message):
    raise SystemExit(message)

if len(sys.argv) != 4:
    fail("usage: render_def.py input.def macro.lef output.svg")

def_path, lef_path, svg_path = map(Path, sys.argv[1:])
def_text = def_path.read_text(errors="replace")
lef_text = lef_path.read_text(errors="replace")

die = re.search(r"DIEAREA\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)\s*\(\s*(-?\d+)\s+(-?\d+)\s*\)", def_text, re.S)
if not die:
    fail("DEF has no DIEAREA")
dx1, dy1, dx2, dy2 = map(int, die.groups())
dbu_match = re.search(r"UNITS\s+DISTANCE\s+MICRONS\s+(\d+)", def_text)
dbu = int(dbu_match.group(1)) if dbu_match else 1000
scale = 1.0 / dbu
die_w, die_h = (dx2-dx1)*scale, (dy2-dy1)*scale

macro = re.search(r"MACRO\s+DP8TRBlock_128x8\b(.*?)END\s+DP8TRBlock_128x8", lef_text, re.S)
if not macro:
    fail("DP8TRBlock_128x8 macro not found in supplied LEF")
size = re.search(r"SIZE\s+([0-9.]+)\s+BY\s+([0-9.]+)\s*;", macro.group(1))
if not size:
    fail("Macro SIZE not found in LEF")
mw, mh = map(float, size.groups())

components = re.search(r"COMPONENTS\s+\d+\s*;(.*?)END\s+COMPONENTS", def_text, re.S)
if not components:
    fail("DEF has no COMPONENTS section")
placed = []
for item in re.finditer(r"-\s+(\S+)\s+DP8TRBlock_128x8\b(.*?);", components.group(1), re.S):
    inst, body = item.groups()
    loc = re.search(r"\+\s+(?:PLACED|FIXED|COVER)\s+\(\s*(-?\d+)\s+(-?\d+)\s*\)\s+(\w+)", body)
    if not loc:
        continue
    x, y, orient = loc.groups()
    x, y = int(x)*scale, int(y)*scale
    w, h = (mh, mw) if orient in ("E", "W", "FE", "FW") else (mw, mh)
    placed.append((inst, x, y, w, h, orient))

# An empty macro list is a valid checkpoint: still render the die boundary.
pad = max(10.0, max(die_w, die_h)*0.025)
width, height = die_w+2*pad, die_h+2*pad
def sx(x): return x-dx1*scale+pad
def sy(y): return die_h-(y-dy1*scale)+pad
parts = [
    f'<svg xmlns="http://www.w3.org/2000/svg" width="{width*2:.1f}mm" height="{height*2:.1f}mm" viewBox="0 0 {width:.3f} {height:.3f}">',
    '<rect width="100%" height="100%" fill="#171b22"/>',
    f'<rect x="{pad:.3f}" y="{pad:.3f}" width="{die_w:.3f}" height="{die_h:.3f}" fill="#242b35" stroke="#e5e7eb" stroke-width="1.2"/>',
    f'<text x="{pad:.3f}" y="{pad-3:.3f}" fill="#f3f4f6" font-family="sans-serif" font-size="5">Die {die_w:.2f} × {die_h:.2f} µm · DBU {dbu}/µm</text>',
    f'<text x="{pad+3:.3f}" y="{pad+12:.3f}" fill="#cbd5e1" font-family="sans-serif" font-size="6">{len(placed)} placed SRAM macros</text>',
]
for inst, x, y, w, h, orient in placed:
    xx, yy = sx(x), sy(y+h)
    parts.append(f'<rect x="{xx:.3f}" y="{yy:.3f}" width="{w:.3f}" height="{h:.3f}" fill="#9b7548" stroke="#ffd28a" stroke-width="1.2"/>')
    parts.append(f'<text x="{xx+w/2:.3f}" y="{yy+h/2:.3f}" fill="#111827" font-family="sans-serif" font-size="8" text-anchor="middle" dominant-baseline="middle">{inst}</text>')
    parts.append(f'<text x="{xx+w/2:.3f}" y="{yy+h/2+9:.3f}" fill="#111827" font-family="sans-serif" font-size="5" text-anchor="middle">({x:.1f}, {y:.1f}) {orient}</text>')
parts.append('</svg>')
svg_path.parent.mkdir(parents=True, exist_ok=True)
svg_path.write_text("\n".join(parts))
print(f"Rendered die {die_w:.2f} x {die_h:.2f} um with {len(placed)} placed SRAM macros; macro LEF size {mw:.3f} x {mh:.3f} um")
