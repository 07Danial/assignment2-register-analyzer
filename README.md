# Assignment 2 – Register and Memory Operations Analyzer

## A. Project Overview

This assignment explores how an x86-64 processor works with registers, memory and flags. The program `register_analyzer.asm` is written in NASM and is meant to be run step by step in the SASM debugger. It produces no console output: results are checked in the register panel and in memory.

The program:

- loads variables of different sizes into registers;
- shows how writing to AL, AX and EAX affects RAX;
- demonstrates register, immediate and memory addressing modes;
- produces and inspects the ZF, CF, SF and OF flags;
- performs AND, OR, XOR and NOT and stores the results in memory.

A `nop` follows each experiment. It does nothing and gives a convenient line for a breakpoint.

### Project structure

```
assignment2-register-analyzer/
├── src/register_analyzer.asm
├── docs/screenshots/
├── README.md
└── .gitignore
```

## B. Register Organization

### General-purpose registers

x86-64 has sixteen 64-bit general-purpose registers: RAX, RBX, RCX, RDX, RSI, RDI, RBP, RSP and R8–R15. They hold operands, addresses and results. Some have conventional roles: RAX often holds results, RCX is used as a counter, RDX extends RAX in multiplication and division. RSP and RBP are normally reserved for the stack.

### Register sizes and relationships

The smaller names are not separate registers. They are parts of the same 64-bit register.

| 64-bit | 32-bit | 16-bit | High 8-bit (bits 8–15) | Low 8-bit (bits 0–7) |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

### Loading the variables

`value_a`, `value_b` and `value_c` are loaded into RAX, RBX and RCX. `byte_data` is then loaded into AL, which replaces the low byte of RAX (100 becomes 0x3A). `word_data` is loaded into DX and changes only the low 16 bits of RDX, so the upper bits keep their previous value.

### RAX experiment

| Instruction | RAX | EAX | AX | AH | AL |
|---|---|---|---|---|---|
| `mov rax, 0x123456789ABCDEF0` | 0x123456789ABCDEF0 | 0x9ABCDEF0 | 0xDEF0 | 0xDE | 0xF0 |
| `mov al, 0x55` | 0x123456789ABCDE55 | 0x9ABCDE55 | 0xDE55 | 0xDE | 0x55 |
| `mov ax, 0x1122` | 0x123456789ABC1122 | 0x9ABC1122 | 0x1122 | 0x11 | 0x22 |
| `mov eax, 0xAABBCCDD` | 0x00000000AABBCCDD | 0xAABBCCDD | 0xCCDD | 0xCC | 0xDD |

Writing to AL or AX leaves all other bits of RAX unchanged. Writing to EAX clears bits 32–63. This is a rule of the x86-64 architecture: every write to a 32-bit register zero-extends into the full 64-bit register. It lets 32-bit code work without depending on old upper bits, which also avoids a false dependency inside the processor.

Before the modifications:

![RAX before modifications](docs/screenshots/register_before.png)

After writing AL:

![After mov al](docs/screenshots/register_al.png)

After writing AX:

![After mov ax](docs/screenshots/register_ax.png)

After writing EAX:

![After mov eax](docs/screenshots/register_eax.png)

### RBX, RCX and RDX experiments

RBX, RCX and RDX were each loaded with 0x123456789ABCDEF0 and then modified in the same way.

| Instructions | Value of the 64-bit register |
|---|---|
| write 0x55 to BL/CL/DL and 0x66 to BH/CH/DH | 0x123456789ABC6655 |
| write 0x1122 to BX/CX/DX | 0x123456789ABC1122 |
| write 0xAABBCCDD to EBX/ECX/EDX | 0x00000000AABBCCDD |

![RBX: BL and BH](docs/screenshots/rbx_low_high.png)

![RBX: BX](docs/screenshots/rbx_bx.png)

![RBX: EBX](docs/screenshots/rbx_ebx.png)

![RCX: CL and CH](docs/screenshots/rcx_low_high.png)

![RCX: CX](docs/screenshots/rcx_cx.png)

![RCX: ECX](docs/screenshots/rcx_ecx.png)

![RDX: DL and DH](docs/screenshots/rdx_low_high.png)

![RDX: DX](docs/screenshots/rdx_dx.png)

![RDX: EDX](docs/screenshots/rdx_edx.png)

### Special-purpose registers

| Register | Purpose |
|---|---|
| RIP | Instruction pointer: address of the next instruction to execute |
| RFLAGS | Status and control flags |
| RSP | Stack pointer: top of the stack |
| RBP | Base pointer: reference point for the current stack frame |
| CS | Code segment |
| DS | Data segment |
| SS | Stack segment |
| ES | Extra segment |

RAX, RBX, RCX, RDX, RSI, RDI and R8–R15 are used for general calculations. RIP, RFLAGS and the segment registers have special purposes. RSP and RBP are technically general-purpose but are used to manage the stack.

In 64-bit mode memory is essentially flat, so CS, DS, ES and SS play a much smaller role than in older modes. The program does not modify them.

**RIP** advances by the length of each executed instruction, and x86 instructions have different lengths. In the screenshots it goes from `0x401511` to `0x401514` (3 bytes: `nop` and `mov al, 0x55`), then to `0x401519` (5 bytes: `nop` and `mov ax, 0x1122`).

**RSP** stays at `0x60FE60` at all breakpoints, because nothing is pushed or popped between `push rbx` and `pop rbx`.

**RFLAGS** (shown by SASM as `eflags`) stays at `0x202` during the register experiment, because `mov` and `nop` do not change flags.

## C. Addressing Modes

### Register and immediate addressing

| Instruction | Mode | Destination | Source |
|---|---|---|---|
| `mov rax, rbx` | Register | RAX | RBX |
| `mov rcx, 100` | Immediate | RCX | constant 100 |
| `mov rdx, 0x1234` | Immediate | RDX | constant 0x1234 |

A register operand takes its value from a register. An immediate operand is a constant encoded inside the instruction itself.

### Memory addressing

The array is `numbers dq 10, 20, 30, 40, 50`. Each element takes 8 bytes. The general form of an effective address is:

```
address = base + index * scale + displacement
```

- **base**: a register holding a starting address;
- **index**: a register selecting a position;
- **scale**: 1, 2, 4 or 8, here 8 for 64-bit elements;
- **displacement**: a constant offset in bytes.

In the recorded run the array starts at `0x40302B`.

| Mode | Instruction | Effective address | Value | Stored in |
|---|---|---|---|---|
| Direct (RIP-relative) | `mov rax, [rel numbers]` | 0x40302B | 10 | RAX only |
| Register indirect | `mov rax, [rbx]` | 0x40302B | 10 | `indirect_result` |
| Based-indexed | `mov rax, [rbx + rcx*8]`, RCX = 2 | 0x40302B + 16 = 0x40303B | 30 | `third_result` |
| Displacement | `mov rax, [rbx + 8]` | 0x40302B + 8 = 0x403033 | 20 | `second_result` |
| Base + index + displacement | `mov rax, [rbx + rcx*8 + 8]`, RCX = 3 | 0x40302B + 24 + 8 = 0x40304B | 50 | `fifth_result` |

`lea rbx, [rel numbers]` loads the address of the array, not its contents. With `rel`, the address is encoded as an offset from RIP.

![Memory access results](docs/screenshots/addressing_memory.png)

## D. Processor Flags

- **ZF (Zero Flag)**: set when the result is zero.
- **CF (Carry Flag)**: set on an unsigned carry or borrow.
- **SF (Sign Flag)**: a copy of the most significant bit of the result.
- **OF (Overflow Flag)**: set when a signed result does not fit in the operand size.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---|---|---|---|
| 25 - 25 (64-bit) | 0 | 1 | 0 | 0 | 0 |
| 3 - 5 (16-bit) | 0xFFFE | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | 0x80 | 0 | 0 | 1 | 1 |

**25 - 25.** The result is exactly zero, so ZF = 1.

**3 - 5.** As unsigned numbers, 3 is smaller than 5, so a borrow is needed and CF = 1. The result wraps to 0xFFFE. Its bit 15 is 1, so SF = 1. As signed numbers the answer -2 is correct, so OF = 0.

**127 + 1.** 127 is the largest signed 8-bit value. Adding 1 gives 0x80, which means -128 as a signed number, so OF = 1. As unsigned numbers 127 + 1 = 128 fits in 8 bits, so CF = 0.

**Signed overflow and unsigned carry** describe the same bits under two interpretations. CF reports that the unsigned result is out of range. OF reports that the signed result is out of range. The processor updates CF and OF independently, and the program decides which one is meaningful.

SASM lists only the flags that are set. Other names in the list (PF, AF, IF) are not part of this analysis.

After `sub rax, 25`:

![Zero flag](docs/screenshots/flags_zf.png)

After `sub ax, 5`:

![Carry and sign flags](docs/screenshots/flags_cf_sf.png)

After `add al, 1`:

![Overflow flag](docs/screenshots/flags_of.png)

## E. Bitwise Operations

Operands: `bit_a = 0x3C`, `bit_b = 0x0F`.

| Operation | Operand A | Operand B | Result |
|---|---|---|---|
| AND | 0x3C (00111100) | 0x0F (00001111) | 0x0C (00001100) |
| OR | 0x3C (00111100) | 0x0F (00001111) | 0x3F (00111111) |
| XOR | 0x3C (00111100) | 0x0F (00001111) | 0x33 (00110011) |
| NOT | 0x3C (00111100) | — | 0xC3 (11000011) |

- **AND** gives 1 only where both bits are 1. Bits 2 and 3 remain set. It is used to keep or clear selected bits.
- **OR** gives 1 where at least one bit is 1. Bits 0–5 are set. It is used to set bits.
- **XOR** gives 1 where the bits differ: bits 0, 1, 4 and 5. It is used to toggle bits.
- **NOT** inverts every bit of one operand. It does not modify any flags, while AND, OR and XOR clear CF and OF and set ZF and SF according to the result. In the screenshots `eflags` is the same (`0x206`) after XOR and after NOT.

The results are stored in `and_result`, `or_result`, `xor_result` and `not_result`. In the screenshots RAX looks like `0xFF0C`: the result is the low byte (AL), and `0xFF` in AH is left over from the earlier flag experiments.

AND:

![AND](docs/screenshots/bitwise_and.png)

OR:

![OR](docs/screenshots/bitwise_or.png)

XOR:

![XOR](docs/screenshots/bitwise_xor.png)

NOT:

![NOT](docs/screenshots/bitwise_not.png)

Results in memory:

![Results in memory](docs/screenshots/bitwise_memory.png)

## F. Instructions to Compile and Run

**Environment:** Windows, SASM with the NASM assembler, x64 mode.

1. Clone or download the repository.
2. Open SASM. In **Settings → Build**, select **NASM** and **x64**.
3. Open `src/register_analyzer.asm` with **File → Open**.
4. Build with **Build → Build** and run with **Build → Run**.
5. To inspect the program, set breakpoints on the `nop` lines, start the debugger and enable **Show registers**.
6. To check memory, use the GDB command line, for example `x/gd &third_result` or `x/bx &and_result`.

**Source file:** `src/register_analyzer.asm`

## G. Reflection

This assignment showed me that AL, AX, EAX and RAX are views of one register, so changing a small part changes the whole value. The 32-bit case was the least obvious, because writing EAX also clears the upper half of RAX. Addressing modes showed how the same array can be reached through a label, through a register, or through a calculated address, where the element size determines the scale. Flags matter because they record what happened during an operation, and conditional jumps rely on them.

Bitwise operations are used to test, set, clear and toggle individual bits, for example in permission masks, hardware control registers and colour values. The main difficulty was inspecting the processor state at the right moment, since a later instruction can overwrite a register or a flag. Placing a breakpoint directly after each operation solved this.
