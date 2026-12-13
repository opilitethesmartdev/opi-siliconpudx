#!/usr/bin/env python3
"""Stream a saved OpenROAD DEF through GF180 LEF/GDS and render the actual layout."""
from __future__ import annotations

import argparse
from pathlib import Path
import sys

import klayout.db as pya
import gdstk


def require_one(paths, description):
    paths = sorted(paths)
    if not paths:
        raise SystemExit(f"Could not find {description}")
    return paths[0]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--def", dest="def_file", required=True, type=Path)
    parser.add_argument("--pdk-root", required=True, type=Path)
    parser.add_argument("--project-root", required=True, type=Path)
    parser.add_argument("--output-gds", required=True, type=Path)
    parser.add_argument("--output-svg", required=True, type=Path)
    args = parser.parse_args()

    pdk = args.pdk_root / "gf180mcuD"
    if not pdk.is_dir():
        pdk = args.pdk_root

    map_file = require_one(
        pdk.glob("libs.tech/klayout/tech/gf180mcu.map"),
        "GF180 KLayout DEF layer map",
    )
    tech_lef = require_one(
        pdk.glob("libs.ref/*/techlef/*.tlef"),
        "GF180 technology LEF",
    )
    std_lef = require_one(
        pdk.glob("libs.ref/gf180mcu_fd_sc_mcu7t5v0/lef/*.lef"),
        "GF180 7-track standard-cell LEF",
    )

    macro_lefs = [
        args.project_root / "components/sram/macros/128x8dp_3v3r/saad_macros.lef",
        args.project_root / "components/sram/macros/64x8_3v3/gf180mcu_ocd_ip_sram__sram64x8m8wm1.lef",
    ]
    macro_lefs = [str(p) for p in macro_lefs if p.is_file()]

    gds_files = sorted(pdk.glob("libs.ref/*/gds/*.gds"))
    project_gds = [
        args.project_root / "components/sram/macros/128x8dp_3v3r/saad_macros.gds",
        args.project_root / "components/sram/macros/64x8_3v3/gf180mcu_ocd_ip_sram__sram64x8m8wm1.gds",
    ]
    gds_files.extend(p for p in project_gds if p.is_file())
    if not gds_files:
        raise SystemExit("No GF180 or project macro GDS libraries found")

    layout = pya.Layout()
    options = pya.LoadLayoutOptions()
    lefdef = options.lefdef_config
    lefdef.lef_files = [str(tech_lef), str(std_lef), *macro_lefs]
    lefdef.map_file = str(map_file)
    lefdef.macro_layout_files = [str(p) for p in gds_files]
    # Prefer real library GDS cells when a matching FOREIGN cell is present;
    # use LEF geometry as a fallback for cells without a stream layout.
    lefdef.macro_resolution_mode = 0
    options.lefdef_config = lefdef

    print(f"DEF: {args.def_file}")
    print(f"Technology LEF: {tech_lef}")
    print(f"Standard-cell LEF: {std_lef}")
    print(f"Layer map: {map_file}")
    print(f"Library GDS files: {len(gds_files)}")
    layout.read(str(args.def_file), options)

    args.output_gds.parent.mkdir(parents=True, exist_ok=True)
    layout.write(str(args.output_gds))

    lib = gdstk.read_gds(str(args.output_gds))
    tops = lib.top_level()
    if not tops:
        raise SystemExit("Streamed GDS contains no top-level cell")
    top = max(
        tops,
        key=lambda cell: (
            (cell.bounding_box()[1][0] - cell.bounding_box()[0][0])
            * (cell.bounding_box()[1][1] - cell.bounding_box()[0][1])
            if cell.bounding_box() is not None else 0
        ),
    )
    if top.bounding_box() is None:
        raise SystemExit("Top-level GDS cell has no geometry")
    top.write_svg(str(args.output_svg), pad=10)

    bbox = top.bounding_box()
    print(
        f"Rendered actual streamed layout: top={top.name}, "
        f"cells={len(lib.cells)}, "
        f"bbox=({bbox[0][0]:.3f}, {bbox[0][1]:.3f})–"
        f"({bbox[1][0]:.3f}, {bbox[1][1]:.3f}) µm"
    )


if __name__ == "__main__":
    main()
