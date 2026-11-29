# SPDX-License-Identifier: Apache-2.0
"""Smoke test for the Verilog TT wrapper and its shared-SRAM port bundle."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_top_level_and_shared_sram_wiring(dut):
    dut.clk.value = 0
    dut.rst_n.value = 0
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0

    for name in (
        "sram_cs_n", "sram_we_n", "sram_wmask",
        "sram_addr", "sram_wdata", "sram_rdata",
    ):
        assert getattr(dut, name, None) is not None, f"missing top-level port {name}"

    cocotb.start_soon(Clock(dut.clk, 40, unit="ns").start())
    await ClockCycles(dut.clk, 8)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 8)

    assert int(dut.uio_out.value) == 0
    assert int(dut.uio_oe.value) == 0
