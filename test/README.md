# Gate-level functional test

The gate-level test executes a two-instruction program fetched from a host-side
serial-memory model over the design's actual bidirectional memory pins.

| Address | Instruction | Effect |
|---:|---|---|
| `0x0000` | `wrr 0xC8, 0xA5` | Writes `0xA5` to GPSMI output channel 0 (MMIO address `0x08`) |
| `0x0002` | `stp` | Stops the processor |

The test checks:

- The serial request marker, address phases, and returned instruction bytes
  indirectly through the recorded fetch addresses and execution result.
- Both instruction fetch addresses and the exact fetch count.
- No simultaneous processor/host drive of the shared memory bus.
- The GPSMI start bit and all eight data bits, LSB first.
- The processor status output after `stp`.
- No further instruction fetches after stopping.
- No X/Z values on the specific signals used as functional assertions.

## Host model note

The TinyTapeout GL action uses Icarus Verilog, which cannot instantiate
`host/memoryif/SerialMemorySlaveIf.vhdl` directly. Therefore
`serial_memory_slave.v` is a test-only Verilog translation of that VHDL
slave's state machine and request/acknowledge timing.

It follows the current protocol exactly: the master drives an all-ones marker
in IDL; the slave detects that marker, then captures the low and high address
bytes in A0 and A1. The marker is not treated as address data. The model
returns the 24-bit ROM instruction over the shared bus during D0-D2.

This is still a behavioral translation, not mixed-language instantiation of
the VHDL host implementation. The actual processor netlist, top-level bus
pins, and observable GPSMI/status outputs are exercised by the GL test.
