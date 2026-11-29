# SPDX-License-Identifier: Apache-2.0
"""Tests the Verilog TT wrapper and tt-multiplexer-sram-v2 SRAM sideband."""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer


@cocotb.test()
async def test_top_level_and_shared_sram_wiring(dut):
    dut.clk.value = 0
    dut.rst_n.value = 0
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0

    for name in (
        "sram_cs", "sram_we", "sram_wmask",
        "sram_addr", "sram_wdata", "sram_rdata",
    ):
        assert getattr(dut, name, None) is not None, f"missing top-level port {name}"

    cocotb.start_soon(Clock(dut.clk, 40, unit="ns").start())
    await ClockCycles(dut.clk, 8)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 8)

    assert int(dut.uio_out.value) == 0
    assert int(dut.uio_oe.value) == 0

    # Full-word write to bank 0, followed by its synchronous read result.
    dut.test_sram_cs.value = 1
    dut.test_sram_we.value = 1
    dut.test_sram_wmask.value = 0b1111
    dut.test_sram_addr.value = 17
    dut.test_sram_wdata.value = 0xDEADBEEF
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    dut.test_sram_we.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.test_sram_rdata.value) == 0xDEADBEEF

    # Update byte lanes 0 and 2 only; lanes 1 and 3 must be preserved.
    dut.test_sram_we.value = 1
    dut.test_sram_wmask.value = 0b0101
    dut.test_sram_wdata.value = 0x11223344
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    dut.test_sram_we.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.test_sram_rdata.value) == 0xDE22BE44

    # Exercise bank 1 and then verify bank 0 retained its independent data.
    dut.test_sram_we.value = 1
    dut.test_sram_addr.value = 0x111
    dut.test_sram_wmask.value = 0b1111
    dut.test_sram_wdata.value = 0xCAFEBABE
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")

    dut.test_sram_we.value = 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.test_sram_rdata.value) == 0xCAFEBABE

    dut.test_sram_addr.value = 17
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.test_sram_rdata.value) == 0xDE22BE44
