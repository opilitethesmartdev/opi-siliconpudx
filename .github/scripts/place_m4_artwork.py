#!/usr/bin/env python3
"""Place artwork from artwork/assets and artwork/text into free GF180 Metal4 space."""
from __future__ import annotations
import argparse
from pathlib import Path
import sys
import shutil
import textwrap
import io
import klayout.db as kdb
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import yaml

IMAGE_SUFFIXES = {".png", ".jpg", ".jpeg", ".bmp", ".tif", ".tiff", ".webp", ".gif", ".svg"}
LAYER, DATATYPE = 46, 0
TEXT_HEIGHT_UM, IMAGE_HEIGHT_UM, QR_HEIGHT_UM = 4.0, 12.0, 20.0
MAX_ITEM_WIDTH_UM = 28.0
ART_PIXEL_UM = 0.25
FONT_PATHS = ("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/liberation2/LiberationSans-Bold.ttf")

def bitmap_region(bitmap: Image.Image, dbu: float, height_um: float) -> kdb.Region:
    bitmap = bitmap.convert("L")
    width, height = bitmap.size
    scale = height_um / height / dbu
    region = kdb.Region()
    pixels = bitmap.load()
    for row in range(height):
        y0 = round((height - row - 1) * scale)
        y1 = max(y0 + 1, round((height - row) * scale))
        x = 0
        while x < width:
            while x < width and pixels[x, row] < 128:
                x += 1
            start = x
            while x < width and pixels[x, row] >= 128:
                x += 1
            if x > start:
                x0 = round(start * scale)
                x1 = max(x0 + 1, round(x * scale))
                region.insert(kdb.Box(x0, y0, x1, y1))
    region.merge()
    return region

def text_bitmap(value: str) -> Image.Image:
    font_path = next((p for p in FONT_PATHS if Path(p).is_file()), None)
    if font_path is None:
        raise RuntimeError("No supported sans-serif font found on runner")
    font = ImageFont.truetype(font_path, 120)
    lines = textwrap.wrap(value, width=14, break_long_words=True, break_on_hyphens=False)
    rendered = "\n".join(lines or [value])
    scratch = Image.new("L", (8, 8), 0)
    box = ImageDraw.Draw(scratch).multiline_textbbox((0, 0), rendered, font=font, spacing=12)
    image = Image.new("L", (box[2] - box[0] + 8, box[3] - box[1] + 8), 0)
    ImageDraw.Draw(image).multiline_text((4 - box[0], 4 - box[1]), rendered, fill=255, font=font, spacing=12)
    return image.crop(image.getbbox())

def discover_items(root: Path):
    items = []
    qr_url_file = root / "qr_url.txt"
    if qr_url_file.is_file():
        import qrcode
        url = qr_url_file.read_text(encoding="utf-8").strip()
        if url:
            qr = qrcode.QRCode(version=None, error_correction=qrcode.constants.ERROR_CORRECT_H,
                               box_size=8, border=4)
            qr.add_data(url)
            qr.make(fit=True)
            qr_image = qr.make_image(fill_color="black", back_color="white").convert("L")
            qr_mask = qr_image.point(lambda p: 255 if p < 128 else 0)
            items.append((f"qr:{url}", qr_mask, QR_HEIGHT_UM))
    image_dir, text_dir = root / "assets", root / "text"
    if image_dir.exists():
        for path in sorted(image_dir.iterdir()):
            if path.is_file() and path.suffix.lower() in IMAGE_SUFFIXES:
                if path.suffix.lower() == ".svg":
                    import cairosvg
                    rendered = cairosvg.svg2png(url=str(path), output_width=512)
                    source_image = Image.open(io.BytesIO(rendered))
                else:
                    source_image = Image.open(path)
                with source_image as source:
                    rgba = source.convert("RGBA")
                alpha = rgba.getchannel("A")
                grey = rgba.convert("L")
                if alpha.getextrema()[0] < 250:
                    mask = alpha.point(lambda a: 255 if a >= 128 else 0)
                else:
                    px = grey.load()
                    w, h = grey.size
                    border = [px[x, 0] for x in range(w)] + [px[x, h - 1] for x in range(w)]
                    border += [px[0, y] for y in range(h)] + [px[w - 1, y] for y in range(h)]
                    background = sum(border) / max(1, len(border))
                    if background >= 128:
                        mask = grey.point(lambda p: 255 if p < background - 24 else 0)
                    else:
                        mask = grey.point(lambda p: 255 if p > background + 24 else 0)
                if mask.getbbox():
                    height = QR_HEIGHT_UM if path.name.lower().startswith("qr") else IMAGE_HEIGHT_UM
                    items.append((f"image:{path.name}", mask, height))
    if text_dir.exists():
        for path in sorted(text_dir.glob("*.txt")):
            for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                value = line.strip()
                if value and not value.startswith("#"):
                    bitmap = text_bitmap(value)
                    line_count = max(1, len(textwrap.wrap(value, width=14, break_long_words=True, break_on_hyphens=False)))
                    height = 8.0 if path.stem.lower() == "identity" else TEXT_HEIGHT_UM * line_count
                    items.append((f"text:{path.name}:{number}:{value}", bitmap, height))
    items.sort(key=lambda item: item[1].width * item[1].height, reverse=True)
    return items

def candidate_positions(poly_box: kdb.Box, width: int, height: int):
    xs = sorted({poly_box.left, poly_box.right - width, (poly_box.left + poly_box.right - width) // 2})
    ys = sorted({poly_box.bottom, poly_box.top - height, (poly_box.bottom + poly_box.top - height) // 2})
    for y in ys:
        for x in xs:
            if x >= poly_box.left and y >= poly_box.bottom and x + width <= poly_box.right and y + height <= poly_box.top:
                yield x, y

def load_layout(path: Path, items):
    if not path.is_file():
        return [(name, bitmap, height, {"mode": "auto"}) for name, bitmap, height in items]
    config = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
    if not isinstance(config, dict):
        raise SystemExit("artwork/layout.yaml must contain a mapping")
    defaults = config.get("defaults", {})
    if not isinstance(defaults, dict):
        raise SystemExit("layout defaults must be a mapping")
    specs = config.get("items", [])
    if not isinstance(specs, list):
        raise SystemExit("layout items must be a list")
    by_key = {}
    for spec in specs:
        if not isinstance(spec, dict):
            raise SystemExit("Each layout item must be a mapping")
        selector_count = sum(k in spec for k in ("file", "text", "qr"))
        if selector_count != 1:
            raise SystemExit(f"Each layout item needs exactly one selector: {spec}")
        selector = ("image:" + spec["file"] if "file" in spec else
                    "text-value:" + spec["text"] if "text" in spec else "qr")
        if selector in by_key:
            raise SystemExit(f"Duplicate layout selector: {selector}")
        mode = spec.get("mode", defaults.get("mode", "auto"))
        if mode not in ("auto", "manual", "near"):
            raise SystemExit(f"Unsupported placement mode {mode!r} for {selector}")
        if mode in ("manual", "near") and not all(k in spec for k in ("x", "y")):
            raise SystemExit(f"{mode} placement for {selector} requires x and y in micrometres")
        if "height_um" in spec and float(spec["height_um"]) <= 0:
            raise SystemExit(f"height_um must be positive for {selector}")
        by_key[selector] = {**defaults, **spec, "mode": mode}
    configured, matched = [], set()
    for name, bitmap, height in items:
        selector = ("image:" + name.split(":", 1)[1] if name.startswith("image:") else
                    "text-value:" + name.split(":", 3)[-1] if name.startswith("text:") else "qr")
        spec = by_key.get(selector, {**defaults, "mode": defaults.get("mode", "auto")})
        if selector in by_key:
            matched.add(selector)
        configured.append((name, bitmap, float(spec.get("height_um", height)), spec))
    unknown = set(by_key) - matched
    if unknown:
        raise SystemExit("Layout selectors did not match discovered assets: " + ", ".join(sorted(unknown)))
    configured.sort(key=lambda item: (0 if item[3]["mode"] in ("manual", "near") else 1,
                                       -(item[1].width * item[1].height)))
    return configured

def find_position(free, bounds, width, height, dbu, spec):
    mode = spec.get("mode", "auto")
    def fits(x, y):
        if x < bounds.left or y < bounds.bottom or x + width > bounds.right or y + height > bounds.top:
            return False
        footprint = kdb.Region(kdb.Box(x, y, x + width, y + height))
        return (footprint - free).is_empty()
    if mode == "manual":
        x, y = bounds.left + round(float(spec["x"]) / dbu), bounds.bottom + round(float(spec["y"]) / dbu)
        return (x, y) if fits(x, y) else None
    if mode == "near":
        target_x, target_y = bounds.left + round(float(spec["x"]) / dbu), bounds.bottom + round(float(spec["y"]) / dbu)
        step = max(1, round(float(spec.get("near_step_um", 1.0)) / dbu))
        radius = max(0, round(float(spec.get("near_radius_um", 50.0)) / dbu))
        offsets = []
        for oy in range(-radius, radius + 1, step):
            for ox in range(-radius, radius + 1, step):
                distance2 = ox * ox + oy * oy
                if distance2 <= radius * radius:
                    offsets.append((distance2, oy, ox))
        offsets.sort()
        for _, oy, ox in offsets:
            x, y = target_x + ox, target_y + oy
            if fits(x, y):
                return x, y
        return None
    for polygon in free.each():
        for x, y in candidate_positions(polygon.bbox(), width, height):
            if fits(x, y):
                return x, y
    return None

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--gds", required=True, type=Path)
    parser.add_argument("--input", type=Path, default=Path("artwork"))
    parser.add_argument("--report", type=Path, default=Path("artwork-placement-report.txt"))
    parser.add_argument("--layout", type=Path, default=Path("artwork/layout.yaml"))
    parser.add_argument("--submission-dir", type=Path, default=Path("tt_submission"))
    parser.add_argument("--clearance-um", type=float, default=0.60)
    parser.add_argument("--layer", type=int, default=LAYER)
    parser.add_argument("--datatype", type=int, default=DATATYPE)
    args = parser.parse_args()
    if not args.gds.is_file():
        raise SystemExit(f"Final GDS not found: {args.gds}")
    items = load_layout(args.layout, discover_items(args.input))
    if not items:
        print("No artwork assets found; leaving GDS unchanged.")
        return 0
    layout = kdb.Layout()
    layout.read(str(args.gds))
    layer_index = layout.layer(args.layer, args.datatype)
    tops = [cell for cell in layout.top_cells() if not cell.bbox().empty()]
    if not tops:
        raise SystemExit("GDS has no non-empty top-level cell")
    top = max(tops, key=lambda cell: cell.bbox().width() * cell.bbox().height())
    dbu, bounds = layout.dbu, top.bbox()
    original = kdb.Region(top.begin_shapes_rec(layer_index))
    original.merge()
    clearance = max(1, round(args.clearance_um / dbu))
    free = kdb.Region(bounds)
    free -= original.sized(clearance)
    free.merge()
    placed, failed = [], []
    for name, bitmap, height_um, spec in items:
        # Long captions and wide images shrink proportionally to fit narrow M4 corridors.
        if bitmap.width:
            height_um = min(height_um, MAX_ITEM_WIDTH_UM * bitmap.height / bitmap.width)
        target_height = max(1, round(height_um / ART_PIXEL_UM))
        target_width = max(1, round(bitmap.width * target_height / bitmap.height))
        bitmap = bitmap.resize((target_width, target_height), Image.Resampling.LANCZOS)
        bitmap = bitmap.point(lambda p: 255 if p >= 128 else 0)
        if not name.startswith("qr:"):
            bitmap = bitmap.filter(ImageFilter.MaxFilter(3))
        local = bitmap_region(bitmap, dbu, height_um)
        if local.is_empty():
            failed.append(f"{name}: rasterized to no geometry")
            continue
        box = local.bbox()
        width, height = box.width(), box.height()
        position = find_position(free, bounds, width, height, dbu, spec)
        if position is None:
            mode = spec.get("mode", "auto")
            failed.append(f"{name}: {mode} placement failed for {width * dbu:.2f} x {height * dbu:.2f} um")
            continue
        x, y = position
        footprint = kdb.Region(kdb.Box(x, y, x + width, y + height))
        dx, dy = x - box.left, y - box.bottom
        translated = local.transformed(kdb.Trans(dx, dy))
        for polygon in translated.each():
            top.shapes(layer_index).insert(polygon)
        free -= footprint.sized(clearance)
        free.merge()
        mode = spec.get("mode", "auto")
        rel_x, rel_y = (x - bounds.left) * dbu, (y - bounds.bottom) * dbu
        if mode in ("manual", "near"):
            req_x, req_y = float(spec["x"]), float(spec["y"])
            delta = f", requested=({req_x:.3f}, {req_y:.3f}) um, offset=({rel_x - req_x:+.3f}, {rel_y - req_y:+.3f}) um"
        else:
            delta = ""
        placed.append(f"{name}: mode={mode}, x={rel_x:.3f} um, y={rel_y:.3f} um{delta}, size={width * dbu:.3f} x {height * dbu:.3f} um")
    final_region = kdb.Region(top.begin_shapes_rec(layer_index))
    final_region.merge()
    artwork_region = final_region - original
    collision = artwork_region & original.sized(clearance)
    if not collision.is_empty():
        raise SystemExit(f"Clearance verification failed: {collision.count()} polygons")
    report = [f"GDS: {args.gds}", f"Top cell: {top.name}", f"Layout config: {args.layout}",
              f"Origin: ({bounds.left * dbu:.3f}, {bounds.bottom * dbu:.3f}) um",
              f"Layer: {args.layer}/{args.datatype}", f"Clearance: {args.clearance_um:.3f} um",
              f"Assets discovered: {len(items)}", f"Placed: {len(placed)}", f"Unplaced: {len(failed)}",
              "", *placed, "", *[f"UNPLACED: {item}" for item in failed]]
    args.report.write_text("\n".join(report) + "\n", encoding="utf-8")
    print("\n".join(report))
    if failed:
        raise SystemExit("Artwork placement incomplete; see placement report.")
    submission_gds = sorted(args.submission_dir.glob("*.gds"))
    if len(submission_gds) != 1:
        raise SystemExit(f"Expected one submission GDS in {args.submission_dir}, found {len(submission_gds)}")
    submission_oas = submission_gds[0].with_suffix(".oas")
    if not submission_oas.is_file():
        raise SystemExit(f"Submission OASIS file not found: {submission_oas}")
    temporary = args.gds.with_suffix(".artwork.tmp.gds")
    layout.write(str(temporary))
    check = kdb.Layout()
    check.read(str(temporary))
    if not any(not cell.bbox().empty() for cell in check.top_cells()):
        temporary.unlink(missing_ok=True)
        raise SystemExit("Written GDS failed read-back validation")
    oas_temporary = submission_oas.with_suffix(".artwork.tmp.oas")
    check.write(str(oas_temporary))
    # Replace both the LibreLane result and the TinyTapeout submission pair.
    temporary.replace(args.gds)
    shutil.copy2(args.gds, submission_gds[0])
    oas_temporary.replace(submission_oas)
    print(f"Updated final GDS: {args.gds}")
    print(f"Updated submission GDS/OAS: {submission_gds[0]} / {submission_oas}")
    return 0

if __name__ == "__main__":
    sys.exit(main())
