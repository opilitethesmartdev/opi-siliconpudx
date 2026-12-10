# SiliconPUdx

Simple 8-bit microcontroller architecure based on the WDR Paper computer ISA, extended with pointer indirection and MMIO interfaces 

**Author: opilitethesmartdev**

## Features: 
- Simplified ISA: 5 base commands + 3 additions 
  - Base ISA from the Matchstick PC (WDR Computer Club)
  - Extended for actual MCU use
- Pointer indirection:
  - Integrated address resolution interface
  - up to two levels of indirection (pointer to pointer to value)
- 64 internal registers
  - Mirrored SRAM for parallel indirection of both parameters
- 16 bits of instructions
- External program loading from host
- MMIO: Memory-mapped IO
  - Interfacing with free pins (GPIO)

## To be implemented (post emulation):
- MMIO extensions
  - UART
  - Interrupts
  - Boolean & arithmetic operations
  - Possibly some cool extension modules (Timers, MAC, ReLU)
- External (persistent) storage (replacing the internal storage)
- Adjustment to ASIC constraints

## ISA
**Base commands:**
```
inc A, B   // increase register A by B
dec A, B   // decrease register A by B

isz A, B   // check if A is equal equal B
           // if false: continue
           // if true: skip next instruction

jmp AA     // jump to instruction A
           // (A is 16-bit, composed from [param0][param1])

stp        // stop program
```
**Implicit:**
```
ndf        // undefined command (throws error when reached)
nop        // do nothing
mss        // hardware miss, only used by external memory controller
           // WARNING: Do NOT use it in the user code. This instruction
                       will NOT update the Program Counter and WILL soft-lock you
```
**Extensions:**
```
wrr A, B   // override register A to value B

bop A, B   // bit operation on bit b B of register A

izb A, B   // check if bit B of register A equals 0
           // (same behavior as isz)
```

## Instruction
Instructions are 24-bit long, and split into multiple parts:
```
[23-22][21-20][19-16][15-8][7-0]
   |      |      |      |     |____ parameter B (8 bit)
   |      |      |      |     
   |      |      |      |__________ parameter A (8 bit) 
   |      |      |      
   |      |      |_________________ command (4 bit)
   |      |     
   |      |________________________ pointer depth of parameter B (2 bit)
   |       
   |_______________________________ pointer depth of parameter A (2 bit)
```

## Pointer indirection
Each instruction has a pointer depth per parameter, currently two bits, which allows for up to 4 levels of indirection:
```
| Depth |           Indirection           |
|-------|---------------------------------|
|   0   | Literal (as is)                 |
|   1   | Register                        |
|   2   | Address of register             |
|   3   | Address of address of register  |
|-------|---------------------------------|
```
This allows up to two levels of conventional pointers, aswell as assigning the value of a register to any command, 
increasing the possibilites of the ISA by a substantial amount. For example:
```
inc 1 6  // Adds 6 to register 1

inc 1 >6 // Adds the value of register 6 to register 1
```
And suddenly, our seemingly arithmetic-less ISA now has register addition and subtraction.

**WARNING:** Note that some commands are inherently treating the parameters as register addresses. For example:
```
wrr 1, 5 // Writes 5 to the register 1
```
In this case, the parameter `1` would inherently be a register (indirection level 1), meaning this parameters can have an extra indirection level:
```
0 : Register (implicit)
1 : Address of register
2 : Address of address of register
3 : Address of address of address of register
```
Which results in *three* levels of conventional pointers, for these specific cases.

## Implicit indirection behavior
As explained above, some commands treat parameters differently, which can cause issues. Therefore, here is
a table of all commands and how they use their parameters:
```
cmd  pr1   pr2
---------------
inc  reg  (lit)
dec  reg  (lit)
isz  reg  (lit)
jmp  lit   ---  // Note: indirection not recommended for values over 256. Only apply indirection for param1
                // (theoretically possible, but would need two registers, since resolved separately)
stp  ---   ---
ndf  ---   ---
nop  ---   ---
wrr  reg   lit
bop  reg   lit
izb  reg   lit
mss  ---   ---
```

## Host UART Interface
Originally meant only for usage on the FPGA, the interface supports standard 115200 baud 8N1 UART, with the following protocol spec:
```
[LEN][B1][B2]...[Bn]
```
where `[LEN]` cannot be bigger than the synthesized buffer size (8 by default).

In Host Communication Mode, it can be used as following:
```
[02][FA][XX]                        read register
[03][FB][XX][YY]                    write register
[03][FC][XX][XX]                    read instruction
[07][FD][XX][XX][YY][YY][YY][YY]    write instruction
```
where `[XX]` represents an address byte and `[YY]` represents a data byte.

When running, the processor can interact through UART freely through MMIO (to be confirmed)

## Command representations
The instruction formal allows us up to 16 different instructions, of which 15 are usable (`ndf` is reserved).
The commands are represented in binary as following:
```
code   cmd 
-----------
 0x0   ndf 
 0x1   nop 
 0x2   inc 
 0x3   dec 
 0x4   isz 
 0x5   jmp 
 0x6   stp 
 0x7   wrr 
 0x8   bop 
 0x9   izb 
 0xA   mss 
```

## Memory Mapped IO
MMIO Address map
```
     | <-0-><-1-><-2-><-3-><-4-><-5-><-6-><-7->
0x00 | (G0I)(G1I)(G2I)(G3I)(G4I)(G5I)[WJL][WJH]
0x08 | [G0O][G1O][G2O][G3O][G4O][G5O][WIL][WIH]
0x10 | [T3A][T3B](T3Q)[RSC][RSA][RSI](RSO)[WDE]
0x18 | [IM0][IM1][IQV][IQP][DVA][DVB](DVO)(DVR)
0x20 | [TM0][TM1][TM2][TM3][TM4][UTX](URX)[RNG]
0x28 | (TC0)(TC1)(TC2)(TC3)(TC4)[MLX][MLA][MLB]
0x30 | [BPX][BPA][BPB](BPO)(ML0)(ML1)(ML2)(ML3)
0x38 | [JPH][JPS][STM](STP)[MSL][UF0][UF1][UF2]
```

### GPSMI 
GxI: GPSMI In Interface
GxO: GPSMI Out Interface

### Watchdog
WDE: Watchdog enable
WJL: Watchdog no-jump limit (low  byte)
WJH: Watchdog no-jump limit (high byte)
WIL: Watchdog identical command limit (low byte)
WIH: Watchdog identical command limit (high byte)

### T3 
T3A: TTT Command byte A
T3B: TTT Command byte B
T3Q: TTT Answer

### Register Secondary Access
RSC: Secondary RegBank Command
RSA: Secondary RegBank Address
RSI: Secondary RegBank In
RSO: Secondary RegBank Out

### Interrupt Interface
IM0:
IM1:
IQP: Interrupt assign placeholder
IQV: Interrupt assign vector

### Jump Placeholder Interface
JPH: Jump Placeholder (select)
JPS: Jump Placeholder set

### Hardware Timer
TMx: Timer Limit (5 bytes)
TCx: Timer Current (5 bytes)

### UART 
URX UART Received data
UTX UART Transmit data
UFx UART Ticks set (3 bytes)

### Machine Learning
MLX: ML Operation
MLA: ML Parameter A
MLB: ML Parameter B
MLx: ML Output (4 bytes)

### Bitwise Operations
BPX: Bitwise Operation
BPA: Bitwise Parameter A
BPB: Bitwise Parameter B
BPO: Bitwise Output

### General Purpose
STM: Status from Master
STP: Status from Peripheral
MSL: Memory Space Latch