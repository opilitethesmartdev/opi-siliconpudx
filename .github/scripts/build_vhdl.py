#!/usr/bin/env python3
"""Synthesize the existing ASIC harness to Verilog without editing project VHDL."""
from pathlib import Path
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[2]
VHDL = ROOT / "src" / "generated.vhdl"
OUT_DIR = ROOT / "src" / "generated"
OUT = OUT_DIR / "asic_harness.v"

def main() -> None:
    if shutil.which("ghdl") is None:
        raise SystemExit("ghdl was not found on PATH")
    if not VHDL.is_file():
        raise SystemExit(f"missing {VHDL}; run combine_vhdl.py first")

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    command = [
        "ghdl", "synth", "-Wno-binding", "--std=08", "--out=verilog",
        str(VHDL), "-e", "asic_harness",
    ]
    with OUT.open("w", encoding="utf-8") as output:
        subprocess.run(command, cwd=ROOT, stdout=output, check=True)

    netlist = OUT.read_text(encoding="utf-8")
    if not re.search(r"\bmodule\s+asic_harness\b", netlist):
        raise SystemExit("GHDL output does not contain module asic_harness")
    expected = ("ram_en", "ram_wren", "ram_mask", "ram_addr", "ram_din", "ram_dout", "instruction")
    missing = [name for name in expected if name not in netlist]
    if missing:
        raise SystemExit(f"GHDL netlist is missing harness ports: {missing}")
    if "gf180mcu_ocd_ip_sram_sram64x8m8wm1" not in netlist:
        raise SystemExit("GHDL netlist does not reference the expected 3.3V register SRAM cell")
    print(f"Synthesized asic_harness: {OUT}")

if __name__ == "__main__":
    main()
