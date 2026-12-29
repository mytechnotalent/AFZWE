# Week 67a: Every Line and Every Step in GDB

This is the second notebook of [Week 67](WEEK067.md), *A Window with raylib: Colors, Layers and Pictures from Data*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 66a](../WEEK066/WEEK066a.md) has stopped. There you also find the source code of `colors`, and the way into `gdb`.

#### Step 49 of 154, line 105: `shl r12d, 16`

*blue is byte 2*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14e1 <main.main_Column+23>:    shl    r12d,0x10
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14e5     <main.main_Column+2…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 16 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x7ff6b39c14e1` and is now `0x7ff6b39c14e5`. The instruction is 4 bytes long (`41 c1 e4 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 154, line 106: `call Draw_Band`

*band 2*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14e5 <main.main_Column+27>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14ea    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14ea`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14e5` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `ea 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14ea`.

#### Step 51 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 52 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
* rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x40`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0xa0               160                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 2 × 80 = 160. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9653850` and is now `0xa0`. `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x202              [ IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held 160 (in hex `0xa0`). The processor calculates 160 + 45 = 205 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xa0` and is now `0xcd`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9653850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9653850` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x46               70                     eflags 0x202              [ IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9653850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9653850` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                   * eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                     eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff000000` (with a sign that is -16777216). The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe20`: `00 00 00 ff`. The same bytes stood there before, so nothing looks different.

#### Step 59 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x40` and is now `0x7ff6b3aa64c8`. `rdx` was `0xcd` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14ea    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 62 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14ea     <main.main_Column+3…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14ea`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14ea`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `ea 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 63 of 154, line 107: `imul r12d, ebx, 0x010101`

*the same in all three bytes*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14ea <main.main_Column+32>:    imul   r12d,ebx,0x10101
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14f1     <main.main_Column+3…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 0 × 65793 = 0. The result goes into `r12d`.
- **Registers:**  `r12` was `0xff000000` and is now `0x0`. `rip` was `0x7ff6b39c14ea` and is now `0x7ff6b39c14f1`. The instruction is 7 bytes long (`44 69 e3 01 01 01 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 154, line 108: `call Draw_Band`

*band 3*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14f1 <main.main_Column+39>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14f6    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14f6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14f1` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `f6 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14f6`.

#### Step 65 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 66 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
* rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `rbx` holds `0`. The result 64 (in hex `0x40`) goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x40`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0xf0               240                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 3 × 80 = 240. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9653850` and is now `0xf0`. `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held 240 (in hex `0xf0`). The processor calculates 240 + 45 = 285 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xf0` and is now `0x11d`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9653850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9653850` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x46               70                     eflags 0x206              [ PF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9653850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9653850` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                   * eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r12` was `0x0` and is now `0xff000000`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x46               70                     eflags 0x286              [ PF SF IF ]
  rcx 0x40               64                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff000000` (with a sign that is -16777216). The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffe20`: `00 00 00 ff`. The same bytes stood there before, so nothing looks different.

#### Step 73 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x0                0                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x40` and is now `0x7ff6b3aa64c8`. `rdx` was `0x11d` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14f6    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 76 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14f6     <main.main_Column+4…
  rbx 0x0                0                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14f6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14f6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `f6 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 77 of 154, line 109: `xor r13d, r13d`

*back to the first band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14f6 <main.main_Column+44>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14f9     <main.main_Column+4…
  rbx 0x0                0                      r9  0x9653850          157628496            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held `4`.
- **Registers:**  `r13` was `0x4` and is now `0x0`. `rip` was `0x7ff6b39c14f6` and is now `0x7ff6b39c14f9`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 154, line 110: `inc ebx`

*a little brighter*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14f9 <main.main_Column+47>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14fb     <main.main_Column+4…
* rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff6b39c14f9` and is now `0x7ff6b39c14fb`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 154, line 111: `cmp ebx, 256`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14fb <main.main_Column+49>:    cmp    ebx,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1501     <main.main_Column+5…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 256 (in hex `0x100`). Secretly it subtracts: 1 − 256 = -255. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b39c14fb` and is now `0x7ff6b39c1501`. The instruction is 6 bytes long (`81 fb 00 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 154, line 112: `jl .main_Column`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1501 <main.main_Column+55>:    jl     0x7ff6b39c14ca <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14ca     <main.main_Column>
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000000         4278190080             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b39c1501` and is now `0x7ff6b39c14ca`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 154, line 99: `mov r12d, ebx`

*red is the lowest byte*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14ca <main.main_Column>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14cd     <main.main_Column+3>
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `1`. Before, `r12d` held `0xff000000`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000000` and is now `0x1`. `rip` was `0x7ff6b39c14ca` and is now `0x7ff6b39c14cd`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 154, line 100: `call Draw_Band`

*band 0*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14cd <main.main_Column+3>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14d2    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14d2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14cd` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `d2 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14d2`.

#### Step 83 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 84 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
* rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x42`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 0 × 80 = 0. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9653850` and is now `0x0`. `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 45 = 45 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x2d`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9653850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9653850` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x46               70                     eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9653850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9653850` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                   * eflags 0x282              [ SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff000001         4278190081             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0001 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0001 result = -16777215`
- **Registers:**  `r12` was `0x1` and is now `0xff000001`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x00    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                     eflags 0x282              [ SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x2d               45                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000001         4278190081             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x01    0x00    0x00    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff000001` (with a sign that is -16777215). Before, the memory at `[rsp+32]` held `0xff000000`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe20` were `00 00 00 ff` and are now `01 00 00 ff`. The lowest byte stands first. As a number that is `0xff000001` (with a sign that is -16777215).

#### Step 91 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000001         4278190081             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x42` and is now `0x7ff6b3aa64c8`. `rdx` was `0x2d` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000001         4278190081             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14d2
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000001         4278190081             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14d2    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 94 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14d2     <main.main_Column+8>
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000001         4278190081             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14d2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14d2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `d2 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 95 of 154, line 101: `mov r12d, ebx`

*load the brightness*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14d2 <main.main_Column+8>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14d5     <main.main_Column+1…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `1`. Before, `r12d` held `0xff000001`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000001` and is now `0x1`. `rip` was `0x7ff6b39c14d2` and is now `0x7ff6b39c14d5`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 154, line 102: `shl r12d, 8`

*green is byte 1*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14d5 <main.main_Column+11>:    shl    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14d9     <main.main_Column+1…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0000 0000 0001 0000 0000 after = 256`
- **Registers:**  `r12` was `0x1` and is now `0x100`. `rip` was `0x7ff6b39c14d5` and is now `0x7ff6b39c14d9`. The instruction is 4 bytes long (`41 c1 e4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 154, line 103: `call Draw_Band`

*band 1*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14d9 <main.main_Column+15>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14de    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14de`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14d9` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `de 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14de`.

#### Step 98 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 99 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
* rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x42`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x50               80                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 1 × 80 = 80. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9653850` and is now `0x50`. `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held 80 (in hex `0x50`). The processor calculates 80 + 45 = 125 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x50` and is now `0x7d`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9653850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9653850` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x46               70                     eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x100              256                    ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9653850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9653850` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                   * eflags 0x286              [ PF SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff000100         4278190336             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000001    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0001 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0001 0000 0000 result = -16776960`
- **Registers:**  `r12` was `0x100` and is now `0xff000100`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x01    0x00    0x00    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                     eflags 0x286              [ PF SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x7d               125                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000100         4278190336             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x01    0x00    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff000100` (with a sign that is -16776960). Before, the memory at `[rsp+32]` held `0xff000001`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe20` were `01 00 00 ff` and are now `00 01 00 ff`. The lowest byte stands first. As a number that is `0xff000100` (with a sign that is -16776960).

#### Step 106 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000100         4278190336             ds     0x2b               43
  rdi 0x2f               47                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x42` and is now `0x7ff6b3aa64c8`. `rdx` was `0x7d` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000100         4278190336             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14de
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000100         4278190336             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14de    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 109 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14de     <main.main_Column+2…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff000100         4278190336             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14de`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14de`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `de 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 110 of 154, line 104: `mov r12d, ebx`

*load the brightness*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14de <main.main_Column+20>:    mov    r12d,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14e1     <main.main_Column+2…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It copies 4 bytes from `ebx` into `r12d`. The number is `1`. Before, `r12d` held `0xff000100`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0xff000100` and is now `0x1`. `rip` was `0x7ff6b39c14de` and is now `0x7ff6b39c14e1`. The instruction is 3 bytes long (`41 89 dc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 154, line 105: `shl r12d, 16`

*blue is byte 2*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14e1 <main.main_Column+23>:    shl    r12d,0x10
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14e5     <main.main_Column+2…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It moves all bits of `r12d` 16 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0001 0000 0000 0000 0000 after = 65536`
- **Registers:**  `r12` was `0x1` and is now `0x10000`. `rip` was `0x7ff6b39c14e1` and is now `0x7ff6b39c14e5`. The instruction is 4 bytes long (`41 c1 e4 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 154, line 106: `call Draw_Band`

*band 2*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14e5 <main.main_Column+27>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14ea    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14ea`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14e5` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `ea 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14ea`.

#### Step 113 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 114 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
* rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x42`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0xa0               160                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 2 × 80 = 160. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9653850` and is now `0xa0`. `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x202              [ IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held 160 (in hex `0xa0`). The processor calculates 160 + 45 = 205 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xa0` and is now `0xcd`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9653850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9653850` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x46               70                     eflags 0x202              [ IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10000            65536                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9653850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9653850` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                   * eflags 0x286              [ PF SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff010000         4278255616             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff000100    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0001 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0001 0000 0000 0000 0000 result = -16711680`
- **Registers:**  `r12` was `0x10000` and is now `0xff010000`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x01    0x00    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                     eflags 0x286              [ PF SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0xcd               205                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010000         4278255616             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x01    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff010000` (with a sign that is -16711680). Before, the memory at `[rsp+32]` held `0xff000100`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe20` were `00 01 00 ff` and are now `00 00 01 ff`. The lowest byte stands first. As a number that is `0xff010000` (with a sign that is -16711680).

#### Step 121 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010000         4278255616             ds     0x2b               43
  rdi 0x2f               47                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x42` and is now `0x7ff6b3aa64c8`. `rdx` was `0xcd` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 122 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010000         4278255616             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14ea
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010000         4278255616             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14ea    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 124 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14ea     <main.main_Column+3…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010000         4278255616             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14ea`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14ea`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `ea 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 125 of 154, line 107: `imul r12d, ebx, 0x010101`

*the same in all three bytes*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14ea <main.main_Column+32>:    imul   r12d,ebx,0x10101
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14f1     <main.main_Column+3…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 1 × 65793 = 65793. The result goes into `r12d`.
- **Registers:**  `r12` was `0xff010000` and is now `0x10101`. `rip` was `0x7ff6b39c14ea` and is now `0x7ff6b39c14f1`. The instruction is 7 bytes long (`44 69 e3 01 01 01 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 154, line 108: `call Draw_Band`

*band 3*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14f1 <main.main_Column+39>:    call   0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1450     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14f6    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6b39c14f6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Band`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6b39c14f1` and is now `0x7ff6b39c1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `f6 14 9c b3 f6 7f 00 00`. As a number that is `0x7ff6b39c14f6`.

#### Step 127 of 154, line 55: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1450 <Draw_Band.Draw_Band_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1454     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6b39c1450` and is now `0x7ff6b39c1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 128 of 154, line 56: `lea ecx, [rbx+rbx+64]`

*every column has 2 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1454 <Draw_Band.Draw_Band_Push_Registers+4>:    lea    ecx,[rbx+rbx*1+0x40]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1458     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
* rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1` and `rbx` holds `1`. The result 66 (in hex `0x42`) goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x42`. `rip` was `0x7ff6b39c1454` and is now `0x7ff6b39c1458`. The instruction is 4 bytes long (`8d 4c 1b 40`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 154, line 57: `imul edx, r13d, 80`

*every band has 80 pixels*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1458 <Draw_Band.Draw_Band_Push_Registers+8>:    imul   edx,r13d,0x50
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0xf0               240                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It multiplies with a sign: 3 × 80 = 240. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9653850` and is now `0xf0`. `rip` was `0x7ff6b39c1458` and is now `0x7ff6b39c145c`. The instruction is 4 bytes long (`41 6b d5 50`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 154, line 58: `add edx, 45`

*the first one begins here*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145c <Draw_Band.Draw_Band_Push_Registers+12>:    add    edx,0x2d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c145f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `edx` held 240 (in hex `0xf0`). The processor calculates 240 + 45 = 285 and puts the result into `edx`.
- **Registers:**  `rdx` was `0xf0` and is now `0x11d`. `rip` was `0x7ff6b39c145c` and is now `0x7ff6b39c145f`. The instruction is 3 bytes long (`83 c2 2d`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 154, line 59: `mov r8d, 2`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6b39c145f <Draw_Band.Draw_Band_Push_Registers+15>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x2                2                    * rip    0x7ff6b39c1465     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9653850`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9653850` and is now `0x2`. `rip` was `0x7ff6b39c145f` and is now `0x7ff6b39c1465`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 154, line 60: `mov r9d, 70`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1465 <Draw_Band.Draw_Band_Push_Registers+21>:    mov    r9d,0x46
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c146b     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x46               70                     eflags 0x206              [ PF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x10101            65793                  ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It puts the number 70 (in hex `0x46`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9653850`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9653850` and is now `0x46`. `rip` was `0x7ff6b39c1465` and is now `0x7ff6b39c146b`. The instruction is 6 bytes long (`41 b9 46 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 154, line 61: `or r12d, 0xFF000000`

*not transparent*

```text
(gdb) x/i $rip
=> 0x7ff6b39c146b <Draw_Band.Draw_Band_Push_Registers+27>:    or     r12d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1472     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                   * eflags 0x282              [ SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010000    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0001 0000 0001 0000 0001 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0001 0000 0001 0000 0001 result = -16711423`
- **Registers:**  `r12` was `0x10101` and is now `0xff010101`. `rip` was `0x7ff6b39c146b` and is now `0x7ff6b39c1472`. The instruction is 7 bytes long (`41 81 cc 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 154, line 62: `mov [rsp+32], r12d`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1472 <Draw_Band.Draw_Band_Push_Registers+34>:    mov    DWORD PTR [rsp+0x20],r12d
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x00    0x00    0x01    0xff
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x2                2                    * rip    0x7ff6b39c1477     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x46               70                     eflags 0x282              [ SF IF ]
  rcx 0x42               66                     r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x11d              285                    r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010101    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/4xb 0x5ffe20
0x5ffe20:    0x01    0x01    0x01    0xff
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6290944 (in hex `0x5ffe00`). It calculates `rsp+0x20` and gets `0x5ffe20`. It copies 4 bytes from `r12d` into the memory at `[rsp+32]`. The number is `0xff010101` (with a sign that is -16711423). Before, the memory at `[rsp+32]` held `0xff010000`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6b39c1472` and is now `0x7ff6b39c1477`. The instruction is 5 bytes long (`44 89 64 24 20`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe20` were `00 00 01 ff` and are now `01 01 01 ff`. The lowest byte stands first. As a number that is `0xff010101` (with a sign that is -16711423).

#### Step 135 of 154, line 63: `call DrawRectangle`

*draw the column*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1477 <Draw_Band.Draw_Band_Push_Registers+39>:    call   0x7ff6b3a00650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x9653850          157628496            * rip    0x7ff6b39c147c     <Draw_Band.Draw_Ban…
  rbx 0x1                1                    * r9  0x9653850          157628496            * eflags 0x202              [ IF ]
* rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
* rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010101    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x42` and is now `0x7ff6b3aa64c8`. `rdx` was `0x11d` and is now `0x9653850`. `r8` was `0x2` and is now `0x9653850`. `r9` was `0x46` and is now `0x9653850`. `rip` was `0x7ff6b39c1477` and is now `0x7ff6b39c147c`. The instruction is 5 bytes long (`e8 d4 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 136 of 154, line 64: `inc r13d`

*go to the next band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147c <Draw_Band.Draw_Band_Push_Registers+44>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c147f     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe00           0x5ffe00               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000004123f40    0x00007ffc11f92f5b
0x5ffe10:    0x0000000004155690    0x0000000000000001
0x5ffe20:    0x00000000ff010101    0x3f80000000000000
0x5ffe30:    0x000000000000002f    0x00007ff6b39c14f6
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x7ff6b39c147c` and is now `0x7ff6b39c147f`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 154, line 66: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c147f <Draw_Band.Draw_Band_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1483     <Draw_Band.Draw_Ban…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff6b39c14f6    0x0000000000004100
0x5ffe48:    0x00007ff6b3aae910    0x00007ff6b3aae910
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x0000000000708c90
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6290944 (in hex `0x5ffe00`). The processor calculates 6290944 + 56 = 6291000 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffe38`. `rip` was `0x7ff6b39c147f` and is now `0x7ff6b39c1483`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 138 of 154, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1483 <Draw_Band.Draw_Band_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14f6     <main.main_Column+4…
  rbx 0x1                1                      r9  0x9653850          157628496              eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6b39c14f6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff6b39c1483` and is now `0x7ff6b39c14f6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `f6 14 9c b3 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 139 of 154, line 109: `xor r13d, r13d`

*back to the first band*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14f6 <main.main_Column+44>:    xor    r13d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14f9     <main.main_Column+4…
  rbx 0x1                1                      r9  0x9653850          157628496            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r13d`. Before, it held `4`.
- **Registers:**  `r13` was `0x4` and is now `0x0`. `rip` was `0x7ff6b39c14f6` and is now `0x7ff6b39c14f9`. The instruction is 3 bytes long (`45 31 ed`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 154, line 110: `inc ebx`

*a little brighter*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14f9 <main.main_Column+47>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14fb     <main.main_Column+4…
* rbx 0x2                2                      r9  0x9653850          157628496            * eflags 0x202              [ IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff6b39c14f9` and is now `0x7ff6b39c14fb`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 154, line 111: `cmp ebx, 256`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14fb <main.main_Column+49>:    cmp    ebx,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c1501     <main.main_Column+5…
  rbx 0x2                2                      r9  0x9653850          157628496            * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 256 (in hex `0x100`). Secretly it subtracts: 2 − 256 = -254. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6b39c14fb` and is now `0x7ff6b39c1501`. The instruction is 6 bytes long (`81 fb 00 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 154, line 112: `jl .main_Column`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1501 <main.main_Column+55>:    jl     0x7ff6b39c14ca <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9653850          157628496            * rip    0x7ff6b39c14ca     <main.main_Column>
  rbx 0x2                2                      r9  0x9653850          157628496              eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6b3aa64c8     140697552970952        r10 0x96d9fb0          158179248              cs     0x33               51
  rdx 0x9653850          157628496              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xff010101         4278255873             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6b39c1501` and is now `0x7ff6b39c14ca`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main+127
(gdb) continue
```

#### Step 143 of 154, line 113: `call EndDrawing`

*show the picture*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1503 <main.main_Column+57>:    call   0x7ff6b39c15a9 <EndDrawing>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6b39c1508     <main.main_Column+6…
  rbx 0x100              256                  * r9  0x0                0                    * eflags 0x202              [ IF ]
* rcx 0x73de30           7593520              * r10 0x7ffd1197a720     140724898604832        cs     0x33               51
* rdx 0x0                0                    * r11 0x3fa800           4171776                ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `EndDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6b3aa64c8` and is now `0x73de30`. `rdx` was `0x9653850` and is now `0x0`. `r8` was `0x9653850` and is now `0x0`. `r9` was `0x9653850` and is now `0x0`. `r10` was `0x96d9fb0` and is now `0x7ffd1197a720`. `r11` was `0x246` and is now `0x3fa800`. `rip` was `0x7ff6b39c1503` and is now `0x7ff6b39c1508`. The instruction is 5 bytes long (`e8 a1 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 144 of 154, line 114: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1508 <main.main_Column+62>:    jmp    0x7ff6b39c14b0 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6b39c14b0     <main.main_Next>
  rbx 0x100              256                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x73de30           7593520                r10 0x7ffd1197a720     140724898604832        cs     0x33               51
  rdx 0x0                0                      r11 0x3fa800           4171776                ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6b39c1508` and is now `0x7ff6b39c14b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 154, line 91: `call WindowShouldClose`

*should the window close?*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 1` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6b39c14b0 <main.main_Next>:    call   0x7ff6b39c1595 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6b39c14b5     <main.main_Next+5>
  rbx 0x100              256                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x73de30           7593520              * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3fa800           4171776                ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x7ffd1197a720` and is now `0x2`. `rip` was `0x7ff6b39c14b0` and is now `0x7ff6b39c14b5`. The instruction is 5 bytes long (`e8 e0 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 146 of 154, line 92: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14b5 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6b39c14b7     <main.main_Next+7>
  rbx 0x100              256                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x73de30           7593520                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3fa800           4171776                ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `test` looks at `al`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6b39c14b5` and is now `0x7ff6b39c14b7`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 154, line 93: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6b39c14b7 <main.main_Next+7>:    jne    0x7ff6b39c150a <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6b39c150a     <main.main_Close>
  rbx 0x100              256                    r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x73de30           7593520                r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3fa800           4171776                ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x00007ff6b3aae910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6b39c14b7` and is now `0x7ff6b39c150a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 154, line 116: `call CloseWindow`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6b39c150a <main.main_Close>:    call   0x7ff6b39e2c50 <CloseWindow>
(gdb) nexti
[Thread 4584.0x14f8 exited with code 0]
[Thread 4584.0x6bb0 exited with code 1]
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c150f     <main.main_Pop_Regi…
  rbx 0x100              256                    r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff6b3a6f6e3     140697552746211        cs     0x33               51
* rdx 0x7ff6b3a6f6e3     140697552746211      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** It calls a function that we did not write: `CloseWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x73de30` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6b3a6f6e3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x2` and is now `0x7ff6b3a6f6e3`. `r11` was `0x3fa800` and is now `0x246`. `rip` was `0x7ff6b39c150a` and is now `0x7ff6b39c150f`. The instruction is 5 bytes long (`e8 41 17 02 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 149 of 154, line 118: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6b39c150f <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c1511     <main.main_Pop_Regi…
  rbx 0x100              256                    r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6b3a6f6e3     140697552746211        cs     0x33               51
  rdx 0x7ff6b3a6f6e3     140697552746211        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6b3aae910
0x5ffe50:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x0000000000708c90    0x0000000000000001
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6b39c150f` and is now `0x7ff6b39c1511`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 154, line 119: `add rsp, 48`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6b39c1511 <main.main_Pop_Registers+2>:    add    rsp,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6b39c1515     <main.main_Pop_Regi…
  rbx 0x100              256                    r9  0x0                0                    * eflags 0x202              [ IF ]
  rcx 0x3                3                      r10 0x7ff6b3a6f6e3     140697552746211        cs     0x33               51
  rdx 0x7ff6b3a6f6e3     140697552746211        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0xffffffff         4294967295             ds     0x2b               43
  rdi 0x2f               47                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6b3aae918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x708820           7374880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x0000000000708c90    0x0000000000000001
0x5ffe80:    0x00007ff6b3aae910    0x00007ff6b39c10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6b3a5f5c0
(gdb) x/7xb 0x7ff6b3a62000
0x7ff6b3a62000 <__data_start__>:    0x43    0x6f    0x6c    0x6f    0x72    0x73    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 48 = 6291056 and puts the result into `rsp`. It gives 48 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe70`. `rip` was `0x7ff6b39c1511` and is now `0x7ff6b39c1515`. The instruction is 4 bytes long (`48 83 c4 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

---

## `board.asm`: the source code

```nasm
;
; FILE: board.asm
;
; DESCRIPTION:
; Draws a chessboard with two loops.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern BeginDrawing                                             ; begins a new picture
extern ClearBackground                                          ; fills the whole window
extern CloseWindow                                              ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern EndDrawing                                               ; shows the finished picture
extern InitWindow                                               ; opens a window
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
WHITE                         equ 0xFFEEF0EB                    ; nearly white
GRAY                          equ 0xFF5A5446                    ; dark gray

SIZE                          equ 44                            ; pixels of one field

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Board", 0                                          ; title of the window

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws 64 fields.
;
; @details A field is bright if row plus column is even.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  mov       ecx, WIDTH                                          ; load the width
  mov       edx, HEIGHT                                         ; load the height
  lea       r8, [Title]                                         ; load address of the title
  call      InitWindow                                          ; open the window
  mov       ecx, 60                                             ; 60 pictures per second
  call      SetTargetFPS                                        ; wait after each picture
.main_Next:
  call      WindowShouldClose                                   ; should the window close?
  test      al, al                                              ; is the answer no?
  jnz       .main_Close                                         ; branch if it should
  call      BeginDrawing                                        ; begin a new picture
  mov       ecx, NIGHT                                          ; load the color
  call      ClearBackground                                     ; fill the window
  xor       ebx, ebx                                            ; begin with row 0
.main_Row:
  xor       r12d, r12d                                          ; begin with column 0
.main_Column:
  mov       eax, GRAY                                           ; expect a dark field
  lea       r10d, [rbx+r12]                                     ; row plus column
  test      r10d, 1                                             ; is it odd?
  jnz       .main_Draw                                          ; yes, it is dark
  mov       eax, WHITE                                          ; no, it is bright
.main_Draw:
  mov       [rsp+32], eax                                       ; load the color
  imul      ecx, r12d, SIZE                                     ; column in pixels
  add       ecx, 144                                            ; the board begins here
  imul      edx, ebx, SIZE                                      ; row in pixels
  add       edx, 24                                             ; the board begins here
  mov       r8d, SIZE                                           ; load the width
  mov       r9d, SIZE                                           ; load the height
  call      DrawRectangle                                       ; draw one field
  inc       r12d                                                ; go to the next column
  cmp       r12d, 8                                             ; compare with the count
  jl        .main_Column                                        ; repeat for the whole row
  inc       ebx                                                 ; go to the next row
  cmp       ebx, 8                                              ; compare with the count
  jl        .main_Row                                           ; repeat for all rows
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                   | **What it does**                                             |
| -------- | -------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`              | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern BeginDrawing`      | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 15       | `extern ClearBackground`   | `ClearBackground` is not in this file. The linker finds it in a library. |
| 16       | `extern CloseWindow`       | `CloseWindow` is not in this file. The linker finds it in a library. |
| 17       | `extern DrawRectangle`     | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 18       | `extern EndDrawing`        | `EndDrawing` is not in this file. The linker finds it in a library. |
| 19       | `extern InitWindow`        | `InitWindow` is not in this file. The linker finds it in a library. |
| 20       | `extern SetTargetFPS`      | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 21       | `extern WindowShouldClose` | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 23       | `global main`              | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `WIDTH equ 640`            | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `HEIGHT equ 400`           | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NIGHT equ 0xFF0E0C08`     | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `WHITE equ 0xFFEEF0EB`     | It gives a number a name: `WHITE` means `0xFFEEF0EB` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `GRAY equ 0xFF5A5446`      | It gives a number a name: `GRAY` means `0xFF5A5446` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `SIZE equ 44`              | It gives a number a name: `SIZE` means `44` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `section .data`            | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Title:`                   | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 39       | `db "Board", 0`            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 45       | `section .text`            | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                    | The function `main` begins here. What it does: Draws 64 fields. |
| 56       | `.main_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                 | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `push r12`                 | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `sub rsp, 56`              | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `mov ecx, WIDTH`           | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `mov edx, HEIGHT`          | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `lea r8, [Title]`          | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call InitWindow`          | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 64       | `mov ecx, 60`              | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 65       | `call SetTargetFPS`        | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 66       | `.main_Next:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 67       | `call WindowShouldClose`   | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 68       | `test al, al`              | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 69       | `jnz .main_Close`          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 70       | `call BeginDrawing`        | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 71       | `mov ecx, NIGHT`           | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 72       | `call ClearBackground`     | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 73       | `xor ebx, ebx`             | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 74       | `.main_Row:`               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Row`. |
| 75       | `xor r12d, r12d`           | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 76       | `.main_Column:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Column`. |
| 77       | `mov eax, GRAY`            | It puts the number `GRAY` (that is 0xFF5A5446) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 78       | `lea r10d, [rbx+r12]`      | It works out the address in `rbx` plus `r12` and puts this address into `r10d`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `test r10d, 1`             | It looks at the bits of `r10d` where the number 1 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 80       | `jnz .main_Draw`           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Draw`. If no, it simply goes on with the next line. |
| 81       | `mov eax, WHITE`           | It puts the number `WHITE` (that is 0xFFEEF0EB) into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 82       | `.main_Draw:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Draw`. |
| 83       | `mov [rsp+32], eax`        | It copies the number in `eax` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 84       | `imul ecx, r12d, SIZE`     | It multiplies the number in `r12d` by the number `SIZE` (that is 44) and puts the product into `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. CF and OF become 1 if the product does not fit. |
| 85       | `add ecx, 144`             | It adds the number 144 to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 86       | `imul edx, ebx, SIZE`      | It multiplies the number in `ebx` by the number `SIZE` (that is 44) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 87       | `add edx, 24`              | It adds the number 24 to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 88       | `mov r8d, SIZE`            | It puts the number `SIZE` (that is 44) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 89       | `mov r9d, SIZE`            | It puts the number `SIZE` (that is 44) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 90       | `call DrawRectangle`       | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 91       | `inc r12d`                 | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `cmp r12d, 8`              | It compares the number in `r12d` (4 bytes) with the number 8. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 93       | `jl .main_Column`          | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Column`. If no, it simply goes on with the next line. |
| 94       | `inc ebx`                  | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 95       | `cmp ebx, 8`               | It compares the number in `ebx` (4 bytes) with the number 8. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 96       | `jl .main_Row`             | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Row`. If no, it simply goes on with the next line. |
| 97       | `call EndDrawing`          | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 98       | `jmp .main_Next`           | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 99       | `.main_Close:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 100      | `call CloseWindow`         | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 101      | `.main_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 102      | `xor eax, eax`             | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 103      | `add rsp, 56`              | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 104      | `pop r12`                  | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `pop rbx`                  | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 106      | `ret`                      | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `board` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK067
PS> nasm -f win64 board.asm
PS> gcc board.obj -o board.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\board.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6e26e1450 in main ()
(gdb) x/i $rip
=> 0x7ff6e26e1450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 67 board
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 283, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e27cea50     140698338519632        r8  0xef7f0            980976               * rip    0x7ff6e26e1451     <main+1>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xe9d88            957832                 eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa3b28dda5e92     179987279404690        cs     0x33               51
  rdx 0xe8c30            953392                 r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff6e27ce910    0x00007ff6e26e10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6e277f5c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff6e27ce910` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff6e26e1450` and is now `0x7ff6e26e1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `10 e9 7c e2 f6 7f 00 00`. As a number that is `0x7ff6e27ce910`.

#### Step 2 of 283, line 58: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e27cea50     140698338519632        r8  0xef7f0            980976               * rip    0x7ff6e26e1453     <main+3>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xe9d88            957832                 eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa3b28dda5e92     179987279404690        cs     0x33               51
  rdx 0xe8c30            953392                 r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff6e27ce910
0x5ffe88:    0x00007ff6e26e10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6e277f5c0    0x00000000005ffedc
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff6e26e1451` and is now `0x7ff6e26e1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 283, line 59: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1453 <main+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e27cea50     140698338519632        r8  0xef7f0            980976               * rip    0x7ff6e26e1457     <main+7>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xe9d88            957832               * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xa3b28dda5e92     179987279404690        cs     0x33               51
  rdx 0xe8c30            953392                 r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 56 = 6291008 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe40`. `rip` was `0x7ff6e26e1453` and is now `0x7ff6e26e1457`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 283, line 60: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1457 <main+7>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e27cea50     140698338519632        r8  0xef7f0            980976               * rip    0x7ff6e26e145c     <main+12>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xe9d88            957832                 eflags 0x202              [ IF ]
* rcx 0x280              640                    r10 0xa3b28dda5e92     179987279404690        cs     0x33               51
  rdx 0xe8c30            953392                 r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff6e26e1457` and is now `0x7ff6e26e145c`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 283, line 61: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6e26e145c <main+12>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e27cea50     140698338519632        r8  0xef7f0            980976               * rip    0x7ff6e26e1461     <main+17>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xe9d88            957832                 eflags 0x202              [ IF ]
  rcx 0x280              640                    r10 0xa3b28dda5e92     179987279404690        cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0xe8c30`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xe8c30` and is now `0x190`. `rip` was `0x7ff6e26e145c` and is now `0x7ff6e26e1461`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 283, line 62: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1461 <main+17>:    lea    r8,[rip+0xa0b98]        # 0x7ff6e2782000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6e27cea50     140698338519632      * r8  0x7ff6e2782000     140698338205696      * rip    0x7ff6e26e1468     <main+24>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xe9d88            957832                 eflags 0x202              [ IF ]
  rcx 0x280              640                    r10 0xa3b28dda5e92     179987279404690        cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6e2782000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0xef7f0` and is now `0x7ff6e2782000`. `rip` was `0x7ff6e26e1461` and is now `0x7ff6e26e1468`. The instruction is 7 bytes long (`4c 8d 05 98 0b 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 283, line 63: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1468 <main+24>:    call   0x7ff6e26e1500 <InitWindow>
(gdb) nexti
[New Thread 13744.0x1ab0]
[New Thread 13744.0x5b00]
[New Thread 13744.0x3ba8]
[New Thread 13744.0x2fc4]
[Thread 13744.0x2fc4 exited with code 0]
[New Thread 13744.0x50fc]
[New Thread 13744.0x6a8]
[New Thread 13744.0x569c]
[New Thread 13744.0x22e4]
[Thread 13744.0x22e4 exited with code 0]
[Thread 13744.0x50fc exited with code 1]
[New Thread 13744.0x59c8]
[New Thread 13744.0x5df0]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6e26e146d     <main+29>
  rbx 0x7ff6e27ce910     140698338519312      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6e27cea50` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff6e2782000` and is now `0xe3830d20`. `r9` was `0xe9d88` and is now `0xbeeb8da01859f727`. `r10` was `0xa3b28dda5e92` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6e26e1468` and is now `0x7ff6e26e146d`. The instruction is 5 bytes long (`e8 93 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 283, line 64: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff6e26e146d <main+29>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6e26e1472     <main+34>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff6e26e146d` and is now `0x7ff6e26e1472`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 283, line 65: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1472 <main+34>:    call   0x7ff6e26e1638 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6e26e1477     <main.main_Next>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x202              [ IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6e26e1472` and is now `0x7ff6e26e1477`. The instruction is 5 bytes long (`e8 c1 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 283, line 67: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1477 <main.main_Next>:    call   0x7ff6e26e1575 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6e26e147c     <main.main_Next+5>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff6e26e1477` and is now `0x7ff6e26e147c`. The instruction is 5 bytes long (`e8 f9 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 283, line 68: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6e26e147c <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6e26e147e     <main.main_Next+7>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6e26e147c` and is now `0x7ff6e26e147e`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 283, line 69: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6e26e147e <main.main_Next+7>:    jne    0x7ff6e26e14e7 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6e26e1480     <main.main_Next+9>
  rbx 0x7ff6e27ce910     140698338519312        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6e26e147e` and is now `0x7ff6e26e1480`. The instruction is 2 bytes long (`75 67`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 283, line 70: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1480 <main.main_Next+9>:    call   0x7ff6e26faca0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd40           6290752              * r8  0x5ffcc0           6290624              * rip    0x7ff6e26e1485     <main.main_Next+14>
  rbx 0x7ff6e27ce910     140698338519312      * r9  0x7ff6e27c6518     140698338485528      * eflags 0x202              [ IF ]
* rcx 0x5ffd40           6290752                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd00           6290688              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd40`. `rcx` was `0x3c` and is now `0x5ffd40`. `rdx` was `0x71c18690` and is now `0x5ffd00`. `r8` was `0xe3830d20` and is now `0x5ffcc0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff6e27c6518`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff6e26e1480` and is now `0x7ff6e26e1485`. The instruction is 5 bytes long (`e8 1b 98 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 283, line 71: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1485 <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd40           6290752                r8  0x5ffcc0           6290624              * rip    0x7ff6e26e148a     <main.main_Next+19>
  rbx 0x7ff6e27ce910     140698338519312        r9  0x7ff6e27c6518     140698338485528        eflags 0x202              [ IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd00           6290688                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000002e    0x00007ffd15f29327
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd40`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd40` and is now `0xff0e0c08`. `rip` was `0x7ff6e26e1485` and is now `0x7ff6e26e148a`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 283, line 72: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff6e26e148a <main.main_Next+19>:    call   0x7ff6e26fac30 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e148f     <main.main_Next+24>
  rbx 0x7ff6e27ce910     140698338519312      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffde0           6290912              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd40` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffde0`. `rdx` was `0x5ffd00` and is now `0x0`. `r8` was `0x5ffcc0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff6e27c6518` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff6e26e148a` and is now `0x7ff6e26e148f`. The instruction is 5 bytes long (`e8 a1 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 283, line 73: `xor ebx, ebx`

*begin with row 0*

```text
(gdb) x/i $rip
=> 0x7ff6e26e148f <main.main_Next+24>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e1491     <main.main_Row>
* rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xe27ce910` (with a sign that is -495130352).
- **Registers:**  `rbx` was `0x7ff6e27ce910` and is now `0x0`. `rip` was `0x7ff6e26e148f` and is now `0x7ff6e26e1491`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 283, line 75: `xor r12d, r12d`

*begin with column 0*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1491 <main.main_Row>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e1494     <main.main_Column>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `1`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff6e26e1491` and is now `0x7ff6e26e1494`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1494 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e1499     <main.main_Column+5>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0xff5a5446`. `rip` was `0x7ff6e26e1494` and is now `0x7ff6e26e1499`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1499 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e149d     <main.main_Column+9>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `0`. The result `0` goes into `r10d`.
- **Registers:**  `rip` was `0x7ff6e26e1499` and is now `0x7ff6e26e149d`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x7ff6e26e149d <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14a4     <main.main_Column+1…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff6e26e149d` and is now `0x7ff6e26e14a4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a4 <main.main_Column+16>:    jne    0x7ff6e26e14ab <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14a6     <main.main_Column+1…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6e26e14a4` and is now `0x7ff6e26e14a6`. The instruction is 2 bytes long (`75 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 283, line 81: `mov eax, WHITE`

*no, it is bright*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a6 <main.main_Column+18>:    mov    eax,0xffeef0eb
(gdb) stepi
(gdb) info registers
* rax 0xffeef0eb         4293849323             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14ab     <main.main_Draw>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xffeef0eb` into `eax`. That fills 4 bytes. Before, `eax` held `0xff5a5446`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff5a5446` and is now `0xffeef0eb`. `rip` was `0x7ff6e26e14a6` and is now `0x7ff6e26e14ab`. The instruction is 5 bytes long (`b8 eb f0 ee ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 283, line 83: `mov [rsp+32], eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14ab <main.main_Draw>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14af     <main.main_Draw+4>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffde0           6290912                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0xeb    0xf0    0xee    0xff
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xffeef0eb` (with a sign that is -1117973). Before, the memory at `[rsp+32]` held `0x15fe9e20`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6e26e14ab` and is now `0x7ff6e26e14af`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15` and are now `eb f0 ee ff`. The lowest byte stands first. As a number that is `0xffeef0eb` (with a sign that is -1117973).

#### Step 24 of 283, line 84: `imul ecx, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14af <main.main_Draw+4>:    imul   ecx,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14b3     <main.main_Draw+8>
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x5ffde0` and is now `0x0`. `rip` was `0x7ff6e26e14af` and is now `0x7ff6e26e14b3`. The instruction is 4 bytes long (`41 6b cc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 283, line 85: `add ecx, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b3 <main.main_Draw+8>:    add    ecx,0x90
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14b9     <main.main_Draw+14>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x90               144                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `ecx` held `0`. The processor calculates 0 + 144 = 144 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x0` and is now `0x90`. `rip` was `0x7ff6e26e14b3` and is now `0x7ff6e26e14b9`. The instruction is 6 bytes long (`81 c1 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 283, line 86: `imul edx, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b9 <main.main_Draw+14>:    imul   edx,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14bc     <main.main_Draw+17>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x90               144                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `edx`.
- **Registers:**  `rip` was `0x7ff6e26e14b9` and is now `0x7ff6e26e14bc`. The instruction is 3 bytes long (`6b d3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 283, line 87: `add edx, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bc <main.main_Draw+17>:    add    edx,0x18
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6e26e14bf     <main.main_Draw+20>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x90               144                    r10 0x0                0                      cs     0x33               51
* rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x18`. `rip` was `0x7ff6e26e14bc` and is now `0x7ff6e26e14bf`. The instruction is 3 bytes long (`83 c2 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 283, line 88: `mov r8d, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bf <main.main_Draw+20>:    mov    r8d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323           * r8  0x2c               44                   * rip    0x7ff6e26e14c5     <main.main_Draw+26>
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x90               144                    r10 0x0                0                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x2c`. `rip` was `0x7ff6e26e14bf` and is now `0x7ff6e26e14c5`. The instruction is 6 bytes long (`41 b8 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 283, line 89: `mov r9d, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14c5 <main.main_Draw+26>:    mov    r9d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x2c               44                   * rip    0x7ff6e26e14cb     <main.main_Draw+32>
  rbx 0x0                0                    * r9  0x2c               44                     eflags 0x206              [ PF IF ]
  rcx 0x90               144                    r10 0x0                0                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x2c`. `rip` was `0x7ff6e26e14c5` and is now `0x7ff6e26e14cb`. The instruction is 6 bytes long (`41 b9 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 283, line 90: `call DrawRectangle`

*draw one field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14cb <main.main_Draw+32>:    call   0x7ff6e2720650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9561750          156637008            * rip    0x7ff6e26e14d0     <main.main_Draw+37>
  rbx 0x0                0                    * r9  0x9561750          156637008            * eflags 0x202              [ IF ]
* rcx 0x7ff6e27c64c8     140698338485448      * r10 0x9613000          157364224              cs     0x33               51
* rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffeef0eb` and is now `0x1`. `rcx` was `0x90` and is now `0x7ff6e27c64c8`. `rdx` was `0x18` and is now `0x9561750`. `r8` was `0x2c` and is now `0x9561750`. `r9` was `0x2c` and is now `0x9561750`. `r10` was `0x0` and is now `0x9613000`. `rip` was `0x7ff6e26e14cb` and is now `0x7ff6e26e14d0`. The instruction is 5 bytes long (`e8 80 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 283, line 91: `inc r12d`

*go to the next column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d0 <main.main_Draw+37>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d3     <main.main_Draw+40>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x7ff6e26e14d0` and is now `0x7ff6e26e14d3`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 283, line 92: `cmp r12d, 8`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d3 <main.main_Draw+40>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d7     <main.main_Draw+44>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `cmp` compares `r12d`, which holds `1`, with the number `8`. Secretly it subtracts: 1 − 8 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6e26e14d3` and is now `0x7ff6e26e14d7`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 283, line 93: `jl .main_Column`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d7 <main.main_Draw+44>:    jl     0x7ff6e26e1494 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e1494     <main.main_Column>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6e26e14d7` and is now `0x7ff6e26e1494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1494 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e1499     <main.main_Column+5>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff5a5446`. `rip` was `0x7ff6e26e1494` and is now `0x7ff6e26e1499`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1499 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e149d     <main.main_Column+9>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448      * r10 0x1                1                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `1`. The result `1` goes into `r10d`.
- **Registers:**  `r10` was `0x9613000` and is now `0x1`. `rip` was `0x7ff6e26e1499` and is now `0x7ff6e26e149d`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x7ff6e26e149d <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14a4     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x1                1                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff6e26e149d` and is now `0x7ff6e26e14a4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a4 <main.main_Column+16>:    jne    0x7ff6e26e14ab <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14ab     <main.main_Draw>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x1                1                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6e26e14a4` and is now `0x7ff6e26e14ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 283, line 83: `mov [rsp+32], eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14ab <main.main_Draw>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0xeb    0xf0    0xee    0xff
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14af     <main.main_Draw+4>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x1                1                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x46    0x54    0x5a    0xff
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xff5a5446` (with a sign that is -10857402). Before, the memory at `[rsp+32]` held `0xffeef0eb`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6e26e14ab` and is now `0x7ff6e26e14af`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `eb f0 ee ff` and are now `46 54 5a ff`. The lowest byte stands first. As a number that is `0xff5a5446` (with a sign that is -10857402).

#### Step 39 of 283, line 84: `imul ecx, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14af <main.main_Draw+4>:    imul   ecx,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14b3     <main.main_Draw+8>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
* rcx 0x2c               44                     r10 0x1                1                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 1 × 44 = 44. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6e27c64c8` and is now `0x2c`. `rip` was `0x7ff6e26e14af` and is now `0x7ff6e26e14b3`. The instruction is 4 bytes long (`41 6b cc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 283, line 85: `add ecx, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b3 <main.main_Draw+8>:    add    ecx,0x90
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14b9     <main.main_Draw+14>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
* rcx 0xbc               188                    r10 0x1                1                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `ecx` held 44 (in hex `0x2c`). The processor calculates 44 + 144 = 188 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x2c` and is now `0xbc`. `rip` was `0x7ff6e26e14b3` and is now `0x7ff6e26e14b9`. The instruction is 6 bytes long (`81 c1 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 283, line 86: `imul edx, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b9 <main.main_Draw+14>:    imul   edx,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14bc     <main.main_Draw+17>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x206              [ PF IF ]
  rcx 0xbc               188                    r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9561750` and is now `0x0`. `rip` was `0x7ff6e26e14b9` and is now `0x7ff6e26e14bc`. The instruction is 3 bytes long (`6b d3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 283, line 87: `add edx, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bc <main.main_Draw+17>:    add    edx,0x18
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14bf     <main.main_Draw+20>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0xbc               188                    r10 0x1                1                      cs     0x33               51
* rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x18`. `rip` was `0x7ff6e26e14bc` and is now `0x7ff6e26e14bf`. The instruction is 3 bytes long (`83 c2 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 283, line 88: `mov r8d, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bf <main.main_Draw+20>:    mov    r8d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894           * r8  0x2c               44                   * rip    0x7ff6e26e14c5     <main.main_Draw+26>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0xbc               188                    r10 0x1                1                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9561750`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14bf` and is now `0x7ff6e26e14c5`. The instruction is 6 bytes long (`41 b8 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 283, line 89: `mov r9d, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14c5 <main.main_Draw+26>:    mov    r9d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x2c               44                   * rip    0x7ff6e26e14cb     <main.main_Draw+32>
  rbx 0x0                0                    * r9  0x2c               44                     eflags 0x206              [ PF IF ]
  rcx 0xbc               188                    r10 0x1                1                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9561750`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14c5` and is now `0x7ff6e26e14cb`. The instruction is 6 bytes long (`41 b9 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 283, line 90: `call DrawRectangle`

*draw one field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14cb <main.main_Draw+32>:    call   0x7ff6e2720650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9561750          156637008            * rip    0x7ff6e26e14d0     <main.main_Draw+37>
  rbx 0x0                0                    * r9  0x9561750          156637008            * eflags 0x202              [ IF ]
* rcx 0x7ff6e27c64c8     140698338485448      * r10 0x9613000          157364224              cs     0x33               51
* rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xff5a5446` and is now `0x1`. `rcx` was `0xbc` and is now `0x7ff6e27c64c8`. `rdx` was `0x18` and is now `0x9561750`. `r8` was `0x2c` and is now `0x9561750`. `r9` was `0x2c` and is now `0x9561750`. `r10` was `0x1` and is now `0x9613000`. `rip` was `0x7ff6e26e14cb` and is now `0x7ff6e26e14d0`. The instruction is 5 bytes long (`e8 80 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 283, line 91: `inc r12d`

*go to the next column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d0 <main.main_Draw+37>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d3     <main.main_Draw+40>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x7ff6e26e14d0` and is now `0x7ff6e26e14d3`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 283, line 92: `cmp r12d, 8`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d3 <main.main_Draw+40>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d7     <main.main_Draw+44>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number `8`. Secretly it subtracts: 2 − 8 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6e26e14d3` and is now `0x7ff6e26e14d7`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 283, line 93: `jl .main_Column`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d7 <main.main_Draw+44>:    jl     0x7ff6e26e1494 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e1494     <main.main_Column>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6e26e14d7` and is now `0x7ff6e26e1494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1494 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e1499     <main.main_Column+5>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff5a5446`. `rip` was `0x7ff6e26e1494` and is now `0x7ff6e26e1499`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1499 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e149d     <main.main_Column+9>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448      * r10 0x2                2                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `2`. The result `2` goes into `r10d`.
- **Registers:**  `r10` was `0x9613000` and is now `0x2`. `rip` was `0x7ff6e26e1499` and is now `0x7ff6e26e149d`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x7ff6e26e149d <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14a4     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x2                2                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0010 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff6e26e149d` and is now `0x7ff6e26e14a4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a4 <main.main_Column+16>:    jne    0x7ff6e26e14ab <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14a6     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x2                2                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6e26e14a4` and is now `0x7ff6e26e14a6`. The instruction is 2 bytes long (`75 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 283, line 81: `mov eax, WHITE`

*no, it is bright*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a6 <main.main_Column+18>:    mov    eax,0xffeef0eb
(gdb) stepi
(gdb) info registers
* rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14ab     <main.main_Draw>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x2                2                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xffeef0eb` into `eax`. That fills 4 bytes. Before, `eax` held `0xff5a5446`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff5a5446` and is now `0xffeef0eb`. `rip` was `0x7ff6e26e14a6` and is now `0x7ff6e26e14ab`. The instruction is 5 bytes long (`b8 eb f0 ee ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 283, line 83: `mov [rsp+32], eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14ab <main.main_Draw>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x46    0x54    0x5a    0xff
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14af     <main.main_Draw+4>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x2                2                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0xeb    0xf0    0xee    0xff
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xffeef0eb` (with a sign that is -1117973). Before, the memory at `[rsp+32]` held `0xff5a5446`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6e26e14ab` and is now `0x7ff6e26e14af`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `46 54 5a ff` and are now `eb f0 ee ff`. The lowest byte stands first. As a number that is `0xffeef0eb` (with a sign that is -1117973).

#### Step 55 of 283, line 84: `imul ecx, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14af <main.main_Draw+4>:    imul   ecx,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14b3     <main.main_Draw+8>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x202              [ IF ]
* rcx 0x58               88                     r10 0x2                2                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 2 × 44 = 88. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6e27c64c8` and is now `0x58`. `rip` was `0x7ff6e26e14af` and is now `0x7ff6e26e14b3`. The instruction is 4 bytes long (`41 6b cc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 283, line 85: `add ecx, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b3 <main.main_Draw+8>:    add    ecx,0x90
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14b9     <main.main_Draw+14>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x206              [ PF IF ]
* rcx 0xe8               232                    r10 0x2                2                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `ecx` held 88 (in hex `0x58`). The processor calculates 88 + 144 = 232 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x58` and is now `0xe8`. `rip` was `0x7ff6e26e14b3` and is now `0x7ff6e26e14b9`. The instruction is 6 bytes long (`81 c1 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 283, line 86: `imul edx, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b9 <main.main_Draw+14>:    imul   edx,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14bc     <main.main_Draw+17>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0xe8               232                    r10 0x2                2                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9561750` and is now `0x0`. `rip` was `0x7ff6e26e14b9` and is now `0x7ff6e26e14bc`. The instruction is 3 bytes long (`6b d3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 283, line 87: `add edx, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bc <main.main_Draw+17>:    add    edx,0x18
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14bf     <main.main_Draw+20>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0xe8               232                    r10 0x2                2                      cs     0x33               51
* rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x18`. `rip` was `0x7ff6e26e14bc` and is now `0x7ff6e26e14bf`. The instruction is 3 bytes long (`83 c2 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 283, line 88: `mov r8d, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bf <main.main_Draw+20>:    mov    r8d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323           * r8  0x2c               44                   * rip    0x7ff6e26e14c5     <main.main_Draw+26>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0xe8               232                    r10 0x2                2                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9561750`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14bf` and is now `0x7ff6e26e14c5`. The instruction is 6 bytes long (`41 b8 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 283, line 89: `mov r9d, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14c5 <main.main_Draw+26>:    mov    r9d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x2c               44                   * rip    0x7ff6e26e14cb     <main.main_Draw+32>
  rbx 0x0                0                    * r9  0x2c               44                     eflags 0x206              [ PF IF ]
  rcx 0xe8               232                    r10 0x2                2                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9561750`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14c5` and is now `0x7ff6e26e14cb`. The instruction is 6 bytes long (`41 b9 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 283, line 90: `call DrawRectangle`

*draw one field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14cb <main.main_Draw+32>:    call   0x7ff6e2720650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9561750          156637008            * rip    0x7ff6e26e14d0     <main.main_Draw+37>
  rbx 0x0                0                    * r9  0x9561750          156637008            * eflags 0x202              [ IF ]
* rcx 0x7ff6e27c64c8     140698338485448      * r10 0x9613000          157364224              cs     0x33               51
* rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x2                2                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffeef0eb` and is now `0x1`. `rcx` was `0xe8` and is now `0x7ff6e27c64c8`. `rdx` was `0x18` and is now `0x9561750`. `r8` was `0x2c` and is now `0x9561750`. `r9` was `0x2c` and is now `0x9561750`. `r10` was `0x2` and is now `0x9613000`. `rip` was `0x7ff6e26e14cb` and is now `0x7ff6e26e14d0`. The instruction is 5 bytes long (`e8 80 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 283, line 91: `inc r12d`

*go to the next column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d0 <main.main_Draw+37>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d3     <main.main_Draw+40>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x206              [ PF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `r12d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r12` was `0x2` and is now `0x3`. `rip` was `0x7ff6e26e14d0` and is now `0x7ff6e26e14d3`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 283, line 92: `cmp r12d, 8`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d3 <main.main_Draw+40>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d7     <main.main_Draw+44>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `cmp` compares `r12d`, which holds `3`, with the number `8`. Secretly it subtracts: 3 − 8 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6e26e14d3` and is now `0x7ff6e26e14d7`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 283, line 93: `jl .main_Column`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d7 <main.main_Draw+44>:    jl     0x7ff6e26e1494 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e1494     <main.main_Column>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6e26e14d7` and is now `0x7ff6e26e1494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1494 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e1499     <main.main_Column+5>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff5a5446`. `rip` was `0x7ff6e26e1494` and is now `0x7ff6e26e1499`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1499 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e149d     <main.main_Column+9>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448      * r10 0x3                3                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `3`. The result `3` goes into `r10d`.
- **Registers:**  `r10` was `0x9613000` and is now `0x3`. `rip` was `0x7ff6e26e1499` and is now `0x7ff6e26e149d`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x7ff6e26e149d <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14a4     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x3                3                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0011 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x7ff6e26e149d` and is now `0x7ff6e26e14a4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a4 <main.main_Column+16>:    jne    0x7ff6e26e14ab <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14ab     <main.main_Draw>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x3                3                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Draw`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6e26e14a4` and is now `0x7ff6e26e14ab`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 283, line 83: `mov [rsp+32], eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14ab <main.main_Draw>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0xeb    0xf0    0xee    0xff
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14af     <main.main_Draw+4>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x3                3                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x46    0x54    0x5a    0xff
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xff5a5446` (with a sign that is -10857402). Before, the memory at `[rsp+32]` held `0xffeef0eb`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6e26e14ab` and is now `0x7ff6e26e14af`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `eb f0 ee ff` and are now `46 54 5a ff`. The lowest byte stands first. As a number that is `0xff5a5446` (with a sign that is -10857402).

#### Step 70 of 283, line 84: `imul ecx, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14af <main.main_Draw+4>:    imul   ecx,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14b3     <main.main_Draw+8>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x206              [ PF IF ]
* rcx 0x84               132                    r10 0x3                3                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 3 × 44 = 132. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6e27c64c8` and is now `0x84`. `rip` was `0x7ff6e26e14af` and is now `0x7ff6e26e14b3`. The instruction is 4 bytes long (`41 6b cc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 283, line 85: `add ecx, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b3 <main.main_Draw+8>:    add    ecx,0x90
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14b9     <main.main_Draw+14>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
* rcx 0x114              276                    r10 0x3                3                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `ecx` held 132 (in hex `0x84`). The processor calculates 132 + 144 = 276 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x84` and is now `0x114`. `rip` was `0x7ff6e26e14b3` and is now `0x7ff6e26e14b9`. The instruction is 6 bytes long (`81 c1 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 283, line 86: `imul edx, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b9 <main.main_Draw+14>:    imul   edx,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14bc     <main.main_Draw+17>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0x114              276                    r10 0x3                3                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9561750` and is now `0x0`. `rip` was `0x7ff6e26e14b9` and is now `0x7ff6e26e14bc`. The instruction is 3 bytes long (`6b d3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 283, line 87: `add edx, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bc <main.main_Draw+17>:    add    edx,0x18
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14bf     <main.main_Draw+20>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0x114              276                    r10 0x3                3                      cs     0x33               51
* rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x18`. `rip` was `0x7ff6e26e14bc` and is now `0x7ff6e26e14bf`. The instruction is 3 bytes long (`83 c2 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 283, line 88: `mov r8d, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bf <main.main_Draw+20>:    mov    r8d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894           * r8  0x2c               44                   * rip    0x7ff6e26e14c5     <main.main_Draw+26>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0x114              276                    r10 0x3                3                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9561750`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14bf` and is now `0x7ff6e26e14c5`. The instruction is 6 bytes long (`41 b8 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 283, line 89: `mov r9d, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14c5 <main.main_Draw+26>:    mov    r9d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x2c               44                   * rip    0x7ff6e26e14cb     <main.main_Draw+32>
  rbx 0x0                0                    * r9  0x2c               44                     eflags 0x206              [ PF IF ]
  rcx 0x114              276                    r10 0x3                3                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9561750`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14c5` and is now `0x7ff6e26e14cb`. The instruction is 6 bytes long (`41 b9 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 283, line 90: `call DrawRectangle`

*draw one field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14cb <main.main_Draw+32>:    call   0x7ff6e2720650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9561750          156637008            * rip    0x7ff6e26e14d0     <main.main_Draw+37>
  rbx 0x0                0                    * r9  0x9561750          156637008            * eflags 0x202              [ IF ]
* rcx 0x7ff6e27c64c8     140698338485448      * r10 0x9613000          157364224              cs     0x33               51
* rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x3                3                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xff5a5446` and is now `0x1`. `rcx` was `0x114` and is now `0x7ff6e27c64c8`. `rdx` was `0x18` and is now `0x9561750`. `r8` was `0x2c` and is now `0x9561750`. `r9` was `0x2c` and is now `0x9561750`. `r10` was `0x3` and is now `0x9613000`. `rip` was `0x7ff6e26e14cb` and is now `0x7ff6e26e14d0`. The instruction is 5 bytes long (`e8 80 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 283, line 91: `inc r12d`

*go to the next column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d0 <main.main_Draw+37>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d3     <main.main_Draw+40>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                    * r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `r12d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r12` was `0x3` and is now `0x4`. `rip` was `0x7ff6e26e14d0` and is now `0x7ff6e26e14d3`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 283, line 92: `cmp r12d, 8`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d3 <main.main_Draw+40>:    cmp    r12d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e14d7     <main.main_Draw+44>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `cmp` compares `r12d`, which holds `4`, with the number `8`. Secretly it subtracts: 4 − 8 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6e26e14d3` and is now `0x7ff6e26e14d7`. The instruction is 4 bytes long (`41 83 fc 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 283, line 93: `jl .main_Column`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14d7 <main.main_Draw+44>:    jl     0x7ff6e26e1494 <main.main_Column>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x9561750          156637008            * rip    0x7ff6e26e1494     <main.main_Column>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Column`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6e26e14d7` and is now `0x7ff6e26e1494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 283, line 77: `mov eax, GRAY`

*expect a dark field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1494 <main.main_Column>:    mov    eax,0xff5a5446
(gdb) stepi
(gdb) info registers
* rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e1499     <main.main_Column+5>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x9613000          157364224              cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xff5a5446` into `eax`. That fills 4 bytes. Before, `eax` held `1`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff5a5446`. `rip` was `0x7ff6e26e1494` and is now `0x7ff6e26e1499`. The instruction is 5 bytes long (`b8 46 54 5a ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 283, line 78: `lea r10d, [rbx+r12]`

*row plus column*

```text
(gdb) x/i $rip
=> 0x7ff6e26e1499 <main.main_Column+5>:    lea    r10d,[rbx+r12*1]
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e149d     <main.main_Column+9>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6e27c64c8     140698338485448      * r10 0x4                4                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0` and `r12` holds `4`. The result `4` goes into `r10d`.
- **Registers:**  `r10` was `0x9613000` and is now `0x4`. `rip` was `0x7ff6e26e1499` and is now `0x7ff6e26e149d`. The instruction is 4 bytes long (`46 8d 14 23`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 283, line 79: `test r10d, 1`

*is it odd?*

```text
(gdb) x/i $rip
=> 0x7ff6e26e149d <main.main_Column+9>:    test   r10d,0x1
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14a4     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x4                4                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It works on each pair of bits. It is an `and`, but the result is thrown away and only the flags stay. `0000 0000 0000 0000 0000 0000 0000 0100 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x7ff6e26e149d` and is now `0x7ff6e26e14a4`. The instruction is 7 bytes long (`41 f7 c2 01 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 283, line 80: `jnz .main_Draw`

*yes, it is dark*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a4 <main.main_Column+16>:    jne    0x7ff6e26e14ab <main.main_Draw>
(gdb) stepi
(gdb) info registers
  rax 0xff5a5446         4284109894             r8  0x9561750          156637008            * rip    0x7ff6e26e14a6     <main.main_Column+1…
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x4                4                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6e26e14a4` and is now `0x7ff6e26e14a6`. The instruction is 2 bytes long (`75 05`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 283, line 81: `mov eax, WHITE`

*no, it is bright*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14a6 <main.main_Column+18>:    mov    eax,0xffeef0eb
(gdb) stepi
(gdb) info registers
* rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14ab     <main.main_Draw>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x4                4                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdff5a5446    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number `0xffeef0eb` into `eax`. That fills 4 bytes. Before, `eax` held `0xff5a5446`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff5a5446` and is now `0xffeef0eb`. `rip` was `0x7ff6e26e14a6` and is now `0x7ff6e26e14ab`. The instruction is 5 bytes long (`b8 eb f0 ee ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 283, line 83: `mov [rsp+32], eax`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14ab <main.main_Draw>:    mov    DWORD PTR [rsp+0x20],eax
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0x46    0x54    0x5a    0xff
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14af     <main.main_Draw+4>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6e27c64c8     140698338485448        r10 0x4                4                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/4xb 0x5ffe60
0x5ffe60:    0xeb    0xf0    0xee    0xff
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It copies 4 bytes from `eax` into the memory at `[rsp+32]`. The number is `0xffeef0eb` (with a sign that is -1117973). Before, the memory at `[rsp+32]` held `0xff5a5446`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6e26e14ab` and is now `0x7ff6e26e14af`. The instruction is 4 bytes long (`89 44 24 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `46 54 5a ff` and are now `eb f0 ee ff`. The lowest byte stands first. As a number that is `0xffeef0eb` (with a sign that is -1117973).

#### Step 86 of 283, line 84: `imul ecx, r12d, SIZE`

*column in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14af <main.main_Draw+4>:    imul   ecx,r12d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14b3     <main.main_Draw+8>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x202              [ IF ]
* rcx 0xb0               176                    r10 0x4                4                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 4 × 44 = 176. The result goes into `ecx`.
- **Registers:**  `rcx` was `0x7ff6e27c64c8` and is now `0xb0`. `rip` was `0x7ff6e26e14af` and is now `0x7ff6e26e14b3`. The instruction is 4 bytes long (`41 6b cc 2c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 283, line 85: `add ecx, 144`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b3 <main.main_Draw+8>:    add    ecx,0x90
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14b9     <main.main_Draw+14>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x202              [ IF ]
* rcx 0x140              320                    r10 0x4                4                      cs     0x33               51
  rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `ecx` held 176 (in hex `0xb0`). The processor calculates 176 + 144 = 320 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0xb0` and is now `0x140`. `rip` was `0x7ff6e26e14b3` and is now `0x7ff6e26e14b9`. The instruction is 6 bytes long (`81 c1 90 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 283, line 86: `imul edx, ebx, SIZE`

*row in pixels*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14b9 <main.main_Draw+14>:    imul   edx,ebx,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14bc     <main.main_Draw+17>
  rbx 0x0                0                      r9  0x9561750          156637008            * eflags 0x206              [ PF IF ]
  rcx 0x140              320                    r10 0x4                4                      cs     0x33               51
* rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It multiplies with a sign: 0 × 44 = 0. The result goes into `edx`.
- **Registers:**  `rdx` was `0x9561750` and is now `0x0`. `rip` was `0x7ff6e26e14b9` and is now `0x7ff6e26e14bc`. The instruction is 3 bytes long (`6b d3 2c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 283, line 87: `add edx, 24`

*the board begins here*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bc <main.main_Draw+17>:    add    edx,0x18
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x9561750          156637008            * rip    0x7ff6e26e14bf     <main.main_Draw+20>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0x140              320                    r10 0x4                4                      cs     0x33               51
* rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** `edx` held `0`. The processor calculates 0 + 24 = 24 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x18`. `rip` was `0x7ff6e26e14bc` and is now `0x7ff6e26e14bf`. The instruction is 3 bytes long (`83 c2 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 283, line 88: `mov r8d, SIZE`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14bf <main.main_Draw+20>:    mov    r8d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323           * r8  0x2c               44                   * rip    0x7ff6e26e14c5     <main.main_Draw+26>
  rbx 0x0                0                      r9  0x9561750          156637008              eflags 0x206              [ PF IF ]
  rcx 0x140              320                    r10 0x4                4                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0x9561750`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14bf` and is now `0x7ff6e26e14c5`. The instruction is 6 bytes long (`41 b8 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 283, line 89: `mov r9d, SIZE`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14c5 <main.main_Draw+26>:    mov    r9d,0x2c
(gdb) stepi
(gdb) info registers
  rax 0xffeef0eb         4293849323             r8  0x2c               44                   * rip    0x7ff6e26e14cb     <main.main_Draw+32>
  rbx 0x0                0                    * r9  0x2c               44                     eflags 0x206              [ PF IF ]
  rcx 0x140              320                    r10 0x4                4                      cs     0x33               51
  rdx 0x18               24                     r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It puts the number 44 (in hex `0x2c`) into `r9d`. That fills 4 bytes. Before, `r9d` held `0x9561750`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x9561750` and is now `0x2c`. `rip` was `0x7ff6e26e14c5` and is now `0x7ff6e26e14cb`. The instruction is 6 bytes long (`41 b9 2c 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 283, line 90: `call DrawRectangle`

*draw one field*

```text
(gdb) x/i $rip
=> 0x7ff6e26e14cb <main.main_Draw+32>:    call   0x7ff6e2720650 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x9561750          156637008            * rip    0x7ff6e26e14d0     <main.main_Draw+37>
  rbx 0x0                0                    * r9  0x9561750          156637008            * eflags 0x202              [ IF ]
* rcx 0x7ff6e27c64c8     140698338485448      * r10 0x9613000          157364224              cs     0x33               51
* rdx 0x9561750          156637008              r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x4                4                      ds     0x2b               43
  rdi 0x2e               46                     r13 0xe8c30            953392                 es     0x2b               43
  rbp 0x7ff6e27ce918     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0xe87c0            952256                 gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000004100    0x00007ff6e27ce910
0x5ffe50:    0x00007ff6e27ce910    0x0000000000000001
0x5ffe60:    0x00007ffdffeef0eb    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
(gdb) x/6xb 0x7ff6e2782000
0x7ff6e2782000 <__data_start__>:    0x42    0x6f    0x61    0x72    0x64    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xffeef0eb` and is now `0x1`. `rcx` was `0x140` and is now `0x7ff6e27c64c8`. `rdx` was `0x18` and is now `0x9561750`. `r8` was `0x2c` and is now `0x9561750`. `r9` was `0x2c` and is now `0x9561750`. `r10` was `0x4` and is now `0x9613000`. `rip` was `0x7ff6e26e14cb` and is now `0x7ff6e26e14d0`. The instruction is 5 bytes long (`e8 80 f1 03 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 49 to 150 of the 154 steps of `colors`.** You find all of them in the extra book [47-window.pdf](../textbook/steps/47-window.pdf).

**This page shows the steps 1 to 92 of the 283 steps of `board`.** You find all of them in the extra book [47-window.pdf](../textbook/steps/47-window.pdf).

---

## More Programs

The extra book [47-window.pdf](../textbook/steps/47-window.pdf) shows the steps of the other programs of this chapter, too: `broken` (28), `fixed` (28), `flag` (40), `hud` (44), `stairs` (121), `target` (84).

[Back to Week 67](WEEK067.md)
