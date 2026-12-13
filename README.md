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
- 8-bit dual register space (MMIO-based indirect access and direct switchover)
- 16-bit instruction depth
- External memory interface
- MMIO: Memory-mapped IO
  - GPSMI: General Purpose Serial MMIO Interface
  - UART
  - Boolean Operations Engine

## To be implemented (post emulation):
- MMIO extensions
  - Interrupts
  - Possibly some cool extension modules (Timers, MAC, ReLU)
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

bop A, B   // bit operation on bit B of register A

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

## Register UART Interface
The RegisterUARTIf supports interaction with the Register bank through standard 115200 baud 8N1 UART, with the following protocol spec:

```
[0101][1XXX]
(0x5)
```
where `[XXX]` represents the Register Bank command:
```
[SEL][RD][WR]
  |    |   |___ Write operation
  |    |
  |    |_______ Read operation
  |
  |____________ Select (either current master bank with MMIO or current slave bank)
```

When running, the processor can interact through UART freely through MMIO, and this interface is disabled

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
     | <0/8><1/9><2/A><3/B><4/C><5/D><6/E><7/F>
0xC0 | (G0I)(G1I)(G2I)(G3I)(G4I)(G5I)[UTX](URX)
0xC8 | [G0O][G1O][G2O][G3O][G4O][G5O][UF0][UF1]
0xD0 | [T3A][T3B](T3Q)[RSC][RSA][RSI](RSO)[UF2]
0xD8 | [BPX][BPA][BPB](BPO)[RNG][STM](STP)[MSL]
0xE0 | [TL0][TL1][TL2][TL3][TL4][TL5][TL6](GIS)
0xE8 | (TO0)(TO1)(TO2)(TO3)(TO4)(TO5)(TO6)[RNG]
0xF0 | [AMX][AMA][AMB](AMR)(AM0)(AM1)(AM2)(AM3)
0xF8 | [JOS][JP0][JP1](IS0)(IS1)[IQS][IQM][IQV]
```

### GPSMI 
GxI: GPSMI In Interface
GIS: GPSMI In Status
GxO: GPSMI Out Interface

### T3 
T3A: TTT Command byte A
T3B: TTT Command byte B
T3Q: TTT Answer

### Register Secondary Access
RSC: Secondary RegBank Command
RSA: Secondary RegBank Address
RSI: Secondary RegBank In
RSO: Secondary RegBank Out

### UART 
URX UART Received data
UTX UART Transmit data
UFx UART Ticks set (3 bytes) (defaults to 217 ~ 115200 @ 25 MHz)

### Boolean Operations
BPX: Boolean Operation
BPA: Boolean Parameter A
BPB: Boolean Parameter B
BPO: Boolean Output

### Hardware Timer
TLx: Timer Limit (IRQ Trigger)
TOx: Timer Output (current)

### Arithmetic and ML Unit
AMX: Command
AMA: Parameter A
AMB: Parameter B
AMR: optional remainder (for division)
AMx: 32-bit output

### Jump Override
JOS: Jump Override (Identifier) Set / Activate
JPx: Jump Override value set

### Interrupts
ISx: Interrupt status
IQS: Interrupt slot
IQM: Interrupt mask
IQV: Interrupt vector

### General Purpose
STM: Status from Master
STP: Status from Peripherals
RNG: Random Number Generator
MSL: Memory Space Latch

## Status From Peripherals
```
<-7-><-6-><-5-><-4-><-3-><-2-><-1-><-0->
[TXR][RXA]--------------------[o 1][o 0]
```