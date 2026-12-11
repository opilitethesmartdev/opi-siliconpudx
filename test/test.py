# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer


async def tick(dut):
    await RisingEdge(dut.clk)
    # Allow the gate-level combinational paths to settle after the active edge.
    await Timer(2, unit="ns")


def bus_state(dut):
    master_oe = int(dut.uio_oe.value)
    host_oe = int(dut.memory_oe.value)
    assert master_oe in (0x00, 0xFF), (
        f"unexpected processor memory-bus drive mask 0x{master_oe:02X}"
    )
    assert host_oe in (0x00, 0xFF), (
        f"unexpected host memory-bus drive mask 0x{host_oe:02X}"
    )
    assert not (master_oe and host_oe), (
        f"serial memory bus contention: processor OE=0x{master_oe:02X}, "
        f"host OE=0x{host_oe:02X}"
    )


@cocotb.test()
async def test_serial_memory_program(dut):
    """Fetch and execute wrr 0xC8,0xA5 followed by STP from host ROM."""
    dut.clk.value = 0
    dut.rst_n.value = 0
    dut.ena.value = 0
    dut.ui_in.value = 0

    clock = Clock(dut.clk, 40, unit="ns")
    cocotb.start_soon(clock.start())

    await ClockCycles(dut.clk, 8)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 8)

    # In this wrapper, processor enable is ui_in[0]. The standard TT ena
    # input is not the core's run control.
    dut.ui_in.value = 0x01

    # GPSMI output 0 is uo_out[1]. It emits a high start bit followed by
    # the byte LSB-first. Check the memory bus on every observed cycle.
    start_seen = False
    for _ in range(1000):
        await tick(dut)
        bus_state(dut)
        if int(dut.uo_out.value) & 0x02:
            start_seen = True
            break

    assert start_seen, "program did not produce the GPSMI output start bit"

    received = []
    for _ in range(8):
        await tick(dut)
        bus_state(dut)
        received.append((int(dut.uo_out.value) >> 1) & 1)

    expected = [(0xA5 >> bit) & 1 for bit in range(8)]
    assert received == expected, (
        f"GPSMI output mismatch: got {received}, expected {expected} "
        "(0xA5, LSB-first)"
    )

    # The wrr instruction advances the PC by two byte-addressed units.
    # The following STP must be fetched from address 2 and stop execution.
    for _ in range(1000):
        await tick(dut)
        bus_state(dut)
        if int(dut.memory_request_count.value) >= 2 and (int(dut.uo_out.value) & 0x01):
            break

    count = int(dut.memory_request_count.value)
    first = int(dut.memory_request_addr0.value)
    second = int(dut.memory_request_addr1.value)

    assert count == 2, f"expected exactly two instruction fetches, observed {count}"
    assert first == 0x0000, f"first instruction fetched from 0x{first:04X}, expected 0x0000"
    assert second == 0x0002, f"STP fetched from 0x{second:04X}, expected 0x0002"
    assert int(dut.uo_out.value) & 0x01, "STP did not set the processor status output"

    # Confirm the core remains stopped rather than immediately restarting.
    for _ in range(30):
        await tick(dut)
        bus_state(dut)
    assert int(dut.memory_request_count.value) == 2, (
        "processor fetched additional instructions after STP"
    )
