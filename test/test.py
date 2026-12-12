# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer


async def tick(dut):
    await RisingEdge(dut.clk)
    # Allow gate-level combinational paths to settle after the active edge.
    await Timer(2, unit="ns")


def resolved_int(signal, description):
    value = signal.value
    assert value.is_resolvable, f"{description} contains X/Z: {value}"
    return int(value)


def resolved_bit(signal, index, description):
    value = signal.value[index]
    assert value.is_resolvable, f"{description}[{index}] contains X/Z: {value}"
    return int(value)


def bus_state(dut):
    master_oe = resolved_int(dut.uio_oe, "processor memory-bus OE")
    host_oe = resolved_int(dut.memory_oe, "host memory-bus OE")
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

    # GPSMI output 0 is uo_out[1]. Its frame is a high start bit followed by
    # the byte LSB-first. Only inspect that pin: unrelated output bits may be
    # legitimately unresolved in a gate-level simulation.
    start_seen = False
    for _ in range(1000):
        await tick(dut)
        bus_state(dut)
        if resolved_bit(dut.uo_out, 1, "GPSMI0 output") == 1:
            start_seen = True
            break

    assert start_seen, "program did not produce the GPSMI output start bit"

    received = []
    for _ in range(8):
        await tick(dut)
        bus_state(dut)
        received.append(resolved_bit(dut.uo_out, 1, "GPSMI0 output"))

    expected = [(0xA5 >> bit) & 1 for bit in range(8)]
    assert received == expected, (
        f"GPSMI output mismatch: got {received}, expected {expected} "
        "(0xA5, LSB-first)"
    )

    # The next instruction must be fetched from byte address 2 and stop.
    stopped = False
    for _ in range(1000):
        await tick(dut)
        bus_state(dut)
        if resolved_int(dut.memory_request_count, "memory request count") >= 2:
            if resolved_bit(dut.uo_out, 0, "processor status") == 1:
                stopped = True
                break

    count = resolved_int(dut.memory_request_count, "memory request count")
    first = resolved_int(dut.memory_request_addr0, "first fetch address")
    second = resolved_int(dut.memory_request_addr1, "second fetch address")

    assert stopped, "processor did not reach the STP status state"
    assert count == 2, f"expected exactly two instruction fetches, observed {count}"
    assert first == 0x0000, f"first instruction fetched from 0x{first:04X}, expected 0x0000"
    assert second == 0x0002, f"STP fetched from 0x{second:04X}, expected 0x0002"

    # Confirm the core remains stopped rather than immediately restarting.
    for _ in range(30):
        await tick(dut)
        bus_state(dut)
    assert resolved_int(dut.memory_request_count, "memory request count") == 2, (
        "processor fetched additional instructions after STP"
    )
