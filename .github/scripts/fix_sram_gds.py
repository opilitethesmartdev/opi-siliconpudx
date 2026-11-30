#!/usr/bin/env python3
"""Normalize the community GF180 SRAM GDS files for LibreLane/TinyTapeout."""

from pathlib import Path

import gdstk

MACROS = (
    {
        "path": Path("components/sram/macros/256x8_3v3/gf180mcu_ocd_ip_sram__sram256x8m8wm1.gds"),
        "source": "gf180mcu_ocd_ip_sram__sram256x8m8wm1",
        "target": "gf180mcu_ocd_ip_sram_sram256x8m8wm1",
        "width": 301.300,
        "height": 224.930,
    },
    {
        "path": Path("components/sram/macros/64x8_3v3/gf180mcu_ocd_ip_sram__sram64x8m8wm1.gds"),
        "source": "gf180mcu_ocd_ip_sram__sram64x8m8wm1",
        "target": "gf180mcu_ocd_ip_sram_sram64x8m8wm1",
        "width": 301.300,
        "height": 152.210,
    },
)
PR_BOUNDARY_LAYER = 0
PR_BOUNDARY_DATATYPE = 0


def is_expected_boundary(polygon: gdstk.Polygon, width: float, height: float) -> bool:
    if polygon.layer != PR_BOUNDARY_LAYER or polygon.datatype != PR_BOUNDARY_DATATYPE:
        return False
    xs = [float(point[0]) for point in polygon.points]
    ys = [float(point[1]) for point in polygon.points]
    return (
        abs(min(xs)) < 1e-6
        and abs(min(ys)) < 1e-6
        and abs(max(xs) - width) < 1e-6
        and abs(max(ys) - height) < 1e-6
    )


def normalize_macro(config: dict[str, str | float | Path]) -> None:
    path = config["path"]
    assert isinstance(path, Path)
    source = str(config["source"])
    target = str(config["target"])
    width = float(config["width"])
    height = float(config["height"])

    if not path.is_file():
        raise SystemExit(f"SRAM GDS not found: {path}")

    library = gdstk.read_gds(str(path))
    source_cells = [cell for cell in library.cells if cell.name == source]
    target_cells = [cell for cell in library.cells if cell.name == target]

    if len(source_cells) == 1 and not target_cells:
        root = source_cells[0]
        root.name = target
    elif not source_cells and len(target_cells) == 1:
        root = target_cells[0]
    else:
        raise SystemExit(
            f"{path}: expected one root named {source!r} or {target!r}; "
            f"found {len(source_cells)} source and {len(target_cells)} target cells"
        )

    if not any(is_expected_boundary(polygon, width, height) for polygon in root.polygons):
        root.add(
            gdstk.rectangle(
                (0.0, 0.0),
                (width, height),
                layer=PR_BOUNDARY_LAYER,
                datatype=PR_BOUNDARY_DATATYPE,
            )
        )

    temporary_path = path.with_suffix(".fixed.gds")
    library.write_gds(str(temporary_path))
    verified = gdstk.read_gds(str(temporary_path))
    verified_roots = [cell for cell in verified.cells if cell.name == target]
    if len(verified_roots) != 1 or not any(
        is_expected_boundary(polygon, width, height) for polygon in verified_roots[0].polygons
    ):
        temporary_path.unlink(missing_ok=True)
        raise SystemExit(f"{path}: output GDS validation failed for {target}")

    temporary_path.replace(path)
    print(f"{path}: normalized top cell to {target}; verified {width:.3f} x {height:.3f} um PR boundary")



def prune_saad_macro_library() -> None:
    """Keep only the instantiated 128x8 dual-port SRAM and its hierarchy."""
    path = Path("components/sram/macros/128x8dp_3v3r/saad_macros.gds")
    root_name = "DP8TRBlock_128x8"

    if not path.is_file():
        raise SystemExit(f"SAAD SRAM GDS not found: {path}")

    library = gdstk.read_gds(str(path))
    roots = [cell for cell in library.cells if cell.name == root_name]
    if len(roots) != 1:
        raise SystemExit(
            f"{path}: expected exactly one {root_name!r} cell; found {len(roots)}"
        )

    # Retain the selected macro and every cell it instantiates. Other macro
    # variants (and cells used exclusively by those variants) are unnecessary.
    keep = set()
    pending = [roots[0]]
    while pending:
        cell = pending.pop()
        if cell in keep:
            continue
        keep.add(cell)
        pending.extend(reference.cell for reference in cell.references)

    removed = [cell for cell in library.cells if cell not in keep]
    if not removed:
        print(f"{path}: already contains only {root_name} and its hierarchy")
        return

    library.remove(*removed)
    temporary_path = path.with_suffix(".pruned.gds")
    library.write_gds(str(temporary_path))
    verified = gdstk.read_gds(str(temporary_path))
    verified_roots = verified.top_level()
    verified_names = {cell.name for cell in verified_roots}
    if verified_names != {root_name}:
        temporary_path.unlink(missing_ok=True)
        raise SystemExit(
            f"{path}: pruned GDS has unexpected top-level cells: "
            f"{sorted(verified_names)}"
        )

    temporary_path.replace(path)
    print(
        f"{path}: retained {root_name} and {len(keep) - 1} dependent cells; "
        f"removed {len(removed)} unused cells"
    )

def main() -> None:
    prune_saad_macro_library()
    for macro in MACROS:
        normalize_macro(macro)


if __name__ == "__main__":
    main()
