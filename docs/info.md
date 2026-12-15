OPI-SiliconPUdx: Simple 8-bit microcontroller architecure based on the WDR Paper computer ISA, extended with pointer indirection and MMIO interfaces 

**Author: opilitethesmartdev**

## Features: 
- Simplified ISA: 5 base commands + 3 additions 
  - Base ISA from the Matchstick PC (WDR Computer Club)
  - Extended for actual MCU use
- Pointer indirection:
  - Integrated address resolution interface
  - up to two levels of indirection (pointer to pointer to value)
- 8-bit register space
- 16-bit instruction depth
- External memory interface
- MMIO: Memory-mapped IO
  - GPSMI: General Purpose Serial MMIO Interface
  - UART
  - Boolean Operations Engine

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

## Memory Mapped IO
MMIO Address map
```
     | <0/8><1/9><2/A><3/B><4/C><5/D><6/E><7/F>
0xE0 | (G0I)(G1I)(G2I)(G3I)(G4I)(G5I)[UTX](URX)
0xE8 | [G0O][G1O][G2O][G3O][G4O][G5O][UF0][UF1]
0xF0 | [T3A][T3B](T3Q)[RSC][RSA][RSI](RSO)[UF2]
0xF8 | [BPX][BPA][BPB](BPO)[RNG][STM](STP)[MSL]
```
