# Gate-level functional test

The gate-level test runs a short instruction program from a test-only serial
memory model connected to the TinyTapeout bidirectional user-I/O bus.

The program is:

| Address | Instruction | Effect |
|---:|---|---|
| `0x0000` | `wrr 0xC8, 0xA5` | Writes `0xA5` to GPSMI output channel 0 (MMIO address `0x08`) |
| `0x0002` | `stp` | Stops the processor |

The test checks:

- Both instruction fetch addresses and the number of fetches.
- No simultaneous processor/host drive of the shared memory bus.
- The GPSMI start bit and all eight data bits, LSB first.
- The processor status output after `stp`.
- No further instruction fetches after stopping.

## Host model note

The GL action currently uses Icarus Verilog, which cannot instantiate the
VHDL implementation in `host/memoryif/SerialMemorySlaveIf.vhdl`. Therefore
`serial_memory_slave.v` is a test-only Verilog behavioral translation of
that slave's address/data state sequence and request/acknowledge behavior.
Because the current TinyTapeout wrapper does not expose the master's `ten`
signal, the adapter recognizes the two address cycles through `uio_oe`.
The actual shared data bus and processor outputs are still exercised through
the top-level TinyTapeout pins.

This adapter should be replaced with the actual host implementation once the
serial-memory interface is made directly usable by the GL testbench.
