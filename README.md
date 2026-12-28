# Instruction set reference
8_bit_5_stage_pipelined_cpu

Custom 8-bit CPU - 16-bit instructions - 8 writable registers

## 1. Opcodes

| Mnemonic | Opcode | Hex | Syntax | Operation |
|---|---|---|---|---|
| NOP | `0000` | `0` | `NOP` | No operation |
| ADD | `0001` | `1` | `ADD Rd, Rs` | Rd ← Rd + Rs |
| SUB | `0010` | `2` | `SUB Rd, Rs` | Rd ← Rd − Rs |
| AND | `0011` | `3` | `AND Rd, Rs` | Rd ← Rd AND Rs |
| OR | `0100` | `4` | `OR Rd, Rs` | Rd ← Rd OR Rs |
| XOR | `0101` | `5` | `XOR Rd, Rs` | Rd ← Rd XOR Rs |
| NOT | `0110` | `6` | `NOT Rd` | Rd ← bitwise complement of Rd |
| SHL | `0111` | `7` | `SHL Rd` | Shift Rd left one bit, zero fill |
| SHR | `1000` | `8` | `SHR Rd` | Shift Rd right one bit, zero fill |
| LDI | `1001` | `9` | `LDI Rd, imm` | Rd ← imm |
| LD | `1010` | `A` | `LD Rd, addr` | Rd ← Memory[addr] |
| ST | `1011` | `B` | `ST Rd, addr` | Memory[addr] ← Rd |
| JMP | `1100` | `C` | `JMP target` | PC ← target |
| JZ | `1101` | `D` | `JZ target` | Jump if Z = 1 |
| JC | `1110` | `E` | `JC target` | Jump if C = 1 |
| HALT | `1111` | `F` | `HALT` | Stop execution |

ADD through SHR update Z (zero), C (carry or subtraction borrow), N (bit 7) and V (signed overflow). Logical operations and shifts clear C and V. All other instructions preserve the flags.

## 2. Instruction formats

| Format | [15:12] | [11:9] | [8] | [7:5] | [4:0] |
|---|---|---|---|---|---|
| Register-register · ADD through XOR | Opcode | Rd | 0 | Rs | 00000 |
| Single-register · NOT, SHL, SHR | Opcode | Rd | 0 | 000 | 00000 |
| Immediate or memory · LDI, LD, ST | Opcode | Rd | 0 | imm/addr[7:5] | imm/addr[4:0] |
| Jump · JMP, JZ, JC | Opcode | 000 | 0 | target[7:5] | target[4:0] |
| No operand · NOP, HALT | Opcode | 000 | 0 | 000 | 00000 |

Bit 15 is the most significant bit. Encode bit 8 and all other unused bits as zero. For immediate, memory and jump instructions, bits [7:0] form a single 8-bit field.

## 3. Special enum values

### wb_sel
| Value | wb from |
|---|---|
| `00` | reserved |
| `01` | alu |
| `10` | imm |
| `11` | mem |

### branch_type
| Value | J - type |
|---|---|
| `00` | reserved |
| `01` | JMP |
| `10` | JZ |
| `11` | JC |
