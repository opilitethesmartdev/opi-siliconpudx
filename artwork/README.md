> [!CAUTION]
> **TEMPORARY ARTWORK-EXPERIMENT OVERRIDE — RE-ENABLE TIMING CHECKS BEFORE MERGING.**
> The current artwork branch sets LibreLane's hold, setup, max-slew, and max-cap checker corner lists to its documented empty-string no-corner sentinel so the physical layout can reach stream-out for artwork testing. Timing-repair stages remain enabled. The override step is additionally guarded so it runs only on `artwork/auto-metal4`; other branches use the normal checker defaults. This is not a valid signoff configuration. Before merging, remove the temporary override entirely, then rerun the full GDS flow and verify timing checks are active.

# Automatic Metal4 artwork

The GDS workflow runs the artwork placer after TinyTapeout stream-out. It discovers supported images in `artwork/assets/`, each non-empty line in `artwork/text/*.txt`, and the QR code in `artwork/qr_url.txt`. Assets are converted to Manhattan polygons on GF180MCU Metal4 (46/0).

## Add artwork

- Put PNG, JPEG, BMP, TIFF, WebP, GIF or SVG files in `artwork/assets/`.
- Put UTF-8 text files in `artwork/text/`; one line is one independent inscription.
- Transparent image backgrounds are preserved. Opaque images are converted using their border colour as the background estimate.
- The runner uses DejaVu Sans Bold.

## Control placement

Edit `artwork/layout.yaml`. Coordinates are in micrometres relative to the lower-left corner of the actual GDS top-cell bounding box (not screenshot pixels).

Each item is selected by exactly one key:

- `file: cat.png` selects an image by filename.
- `text: '"Who me?"'` selects a text inscription by its exact contents.
- `qr: true` selects the generated QR code.

Placement modes:

- `auto`: choose a valid free region automatically (default).
- `manual`: place at exactly `x`/`y`; fail the workflow if the requested rectangle is occupied or outside the die.
- `near`: try the requested `x`/`y` first, then search outward for the closest valid location. It never silently falls back to a distant automatic location.

Example:

```yaml
defaults:
  mode: auto
  near_radius_um: 50
  near_step_um: 1

items:
  - file: cat.png
    mode: manual
    x: 80
    y: 120
    height_um: 18

  - file: angry-french.png
    mode: near
    x: 900
    y: 600
    height_um: 24
    near_radius_um: 75
    near_step_um: 1

  - text: '"Who me?"'
    mode: near
    x: 300
    y: 80
    height_um: 5
```

You can set `mode`, `near_radius_um`, and `near_step_um` under `defaults`, then override them per item. `height_um` controls the rendered height while preserving aspect ratio. The default heights are 12 µm for images, 20 µm for QR, 4 µm per wrapped text line, and 8 µm for identity text.

## Placement and safety

Placement uses the actual hierarchical M4 geometry in the final GDS. Existing routing and power stripes are immutable obstacles. The placer reserves the configured clearance (default 0.60 µm) from existing Metal4 and other artwork. The placement report records the requested mode and final coordinates.

The workflow fails if any asset cannot be placed or clearance verification fails. This geometric check does not replace GF180 DRC/LVS/TinyTapeout precheck.
