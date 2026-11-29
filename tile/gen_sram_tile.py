#!/usr/bin/env python3
"""Generate the 4x4 GF180 tile DEF with the shared-SRAM interface pins."""
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "tt_block_4x4_pgvdd.def")
DST = os.path.join(HERE, "tt_block_4x4_pgvdd_sram.def")
MUX = os.path.join(HERE, "mux_pin_x.json")

SRAM_PINS = (
    [("sram_cs_n", "OUTPUT"), ("sram_we_n", "OUTPUT")]
    + [(f"sram_wmask[{i}]", "OUTPUT") for i in range(4)]
    + [(f"sram_addr[{i}]", "OUTPUT") for i in range(9)]
    + [(f"sram_wdata[{i}]", "OUTPUT") for i in range(32)]
    + [(f"sram_rdata[{i}]", "INPUT") for i in range(32)]
)

PIN_RE = re.compile(
    r"    - (\S+) \+ NET (\S+) \+ DIRECTION (\S+) \+ USE SIGNAL\n"
    r"      \+ PORT\n"
    r"        \+ LAYER (\S+) \( (-?\d+) (-?\d+) \) \( (-?\d+) (-?\d+) \)\n"
    r"        \+ PLACED \( (-?\d+) (-?\d+) \) (\S+) ;\n"
)

def main():
    with open(SRC, encoding="utf-8") as source_file:
        definition = source_file.read()
    with open(MUX, encoding="utf-8") as map_file:
        mux = json.load(map_file)

    xs_um = mux["pins"]
    shift = mux["left_half_shift_um"] / 2
    dbu_match = re.search(r"UNITS DISTANCE MICRONS (\d+)", definition)
    if not dbu_match:
        raise SystemExit("could not find DEF database units")
    dbu = int(dbu_match.group(1))

    std = PIN_RE.findall(definition)
    if len(std) != 43:
        raise SystemExit(f"expected 43 standard pins, found {len(std)}")
    layer, lx0, ly0, lx1, ly1 = std[0][3:8]
    y, orient = std[0][9], std[0][10]

    pins = [(pin[0], pin[2]) for pin in std] + SRAM_PINS
    missing = [name for name, _ in pins if name not in xs_um]
    if missing or len(xs_um) != len(pins):
        raise SystemExit(f"mux pin table mismatch; missing={missing}, map_count={len(xs_um)}")

    def x_of(name):
        return int(round((xs_um[name] + shift) * dbu / 10)) * 10

    new_pins = []
    for name, direction in sorted(pins, key=lambda pin: x_of(pin[0])):
        new_pins.append(
            f"    - {name} + NET {name} + DIRECTION {direction} + USE SIGNAL\n"
            f"      + PORT\n"
            f"        + LAYER {layer} ( {lx0} {ly0} ) ( {lx1} {ly1} )\n"
            f"        + PLACED ( {x_of(name)} {y} ) {orient} ;\n"
        )

    first = PIN_RE.search(definition)
    if first is None:
        raise SystemExit("no standard pins found in DEF")
    start = first.start()
    matches = list(PIN_RE.finditer(definition))
    end = matches[-1].end()
    definition = definition[:start] + "".join(new_pins) + definition[end:]

    old_pins = int(re.search(r"\nPINS (\d+) ;", definition).group(1))
    definition = definition.replace(f"\nPINS {old_pins} ;", f"\nPINS {old_pins + len(SRAM_PINS)} ;", 1)
    old_nets = int(re.search(r"\nNETS (\d+) ;", definition).group(1))
    definition = definition.replace(f"\nNETS {old_nets} ;", f"\nNETS {old_nets + len(SRAM_PINS)} ;", 1)
    net_lines = "".join(f"    - {name} ( PIN {name} ) + USE SIGNAL ;\n" for name, _ in SRAM_PINS)
    definition = definition.replace("END NETS", net_lines + "END NETS", 1)

    with open(DST, "w", encoding="utf-8") as output:
        output.write(definition)

    xs = sorted(x_of(name) for name, _ in pins)
    print(
        f"{DST}: {len(pins)} signal pins, x={xs[0]/dbu:.3f}..{xs[-1]/dbu:.3f} um, "
        f"min pitch={min(b-a for a,b in zip(xs,xs[1:]))/dbu:.3f} um"
    )

if __name__ == "__main__":
    main()
