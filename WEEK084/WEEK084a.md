# Week 84a: Every Line and Every Step in GDB

This is the second notebook of [Week 84](WEEK084.md), *Floors and Ceilings: The Shape of a Leaf and Drawing It*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 83a](../WEEK083/WEEK083a.md) has stopped. There you also find the source code of `where`, and the way into `gdb`.

#### Step 63 of 112, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x7ff73abe148d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1490     <main.main_Next+17>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x666d0e           6712590                r10 0x669100           6721792                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 6716112 (in hex `0x667ad0`). Before, `r12` held `0x6679f0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x6679f0` and is now `0x667ad0`. `rip` was `0x7ff73abe148d` and is now `0x7ff73abe1490`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 112, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe1490 <main.main_Next+17>:    lea    rcx,[rip+0x119b80]        # 0x7ff73acfb017 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1497     <main.main_Next+24>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb017     140699820339223        r10 0x669100           6721792                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb017` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x666d0e` and is now `0x7ff73acfb017`. `rip` was `0x7ff73abe1490` and is now `0x7ff73abe1497`. The instruction is 7 bytes long (`48 8d 0d 80 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 112, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe1497 <main.main_Next+24>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb04a
0x7ff73acfb04a <Places+24>:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe149b     <main.main_Next+28>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669100           6721792                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb04a
0x7ff73acfb04a <Places+24>:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb04a`. That is the address: `0x7ff73acfb04a`. That is the place that we call `Places+24`. It makes a double (8 bytes) from the float 880. The result is 880. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe1497` and is now `0x7ff73abe149b`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb04a` (`Places+24`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 66 of 112, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe149b <main.main_Next+28>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a0     <main.main_Next+33>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669100           6721792                cs     0x33               51
* rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x408b800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x408b800000000000`. `rip` was `0x7ff73abe149b` and is now `0x7ff73abe14a0`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 112, line 76: `cvtss2sd xmm2, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a0 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb04e
0x7ff73acfb04e <Places+28>:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a5     <main.main_Next+38>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669100           6721792                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb04e
0x7ff73acfb04e <Places+28>:    0x00    0x00    0x48    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40890000, 0x0, 0x0}, v2_double = {0x4089000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x89, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40890000, 0x0, 0x0}, v2_int64 = {0x4089000000000000, 0x0}, uint128 = 0x4089000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb04a`. It calculates `rbx+0x4` and gets `0x7ff73acfb04e`. That is the place that we call `Places+28`. It makes a double (8 bytes) from the float 800. The result is 800. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14a0` and is now `0x7ff73abe14a5`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb04e` (`Places+28`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 68 of 112, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a5 <main.main_Next+38>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112              * r8  0x4089000000000000 4650248090236747776  * rip    0x7ff73abe14aa     <main.main_Next+43>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669100           6721792                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40890000, 0x0, 0x0}, v2_double = {0x4089000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x89, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40890000, 0x0, 0x0}, v2_int64 = {0x4089000000000000, 0x0}, uint128 = 0x4089000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4089000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4089000000000000`. `rip` was `0x7ff73abe14a5` and is now `0x7ff73abe14aa`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 112, line 78: `cvtss2sd xmm3, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14aa <main.main_Next+43>:    cvtss2sd xmm3,DWORD PTR [r12]
(gdb) x/4xb 0x667ad0
0x667ad0:    0x00    0x00    0x80    0x42
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112                r8  0x4089000000000000 4650248090236747776  * rip    0x7ff73abe14b0     <main.main_Next+49>
  rbx 0x7ff73acfb04a     140699820339274        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669100           6721792                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x667ad0
0x667ad0:    0x00    0x00    0x80    0x42
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4050, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4050, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40500000, 0x0, 0x0}, v2_double = {0x4050000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x50, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4050, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40500000, 0x0, 0x0}, v2_int64 = {0x4050000000000000, 0x0}, uint128 = 0x4050000000000000}
```

- **What:** First the processor works out the address. `r12` holds 6716112 (in hex `0x667ad0`). That is the address: `0x667ad0`. It makes a double (8 bytes) from the float 64. The result is 64. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14aa` and is now `0x7ff73abe14b0`. The instruction is 6 bytes long (`f3 41 0f 5a 1c 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x667ad0`: `00 00 80 42`. The lowest byte stands first. Reading does not change them. As a float that is 64.

#### Step 70 of 112, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b0 <main.main_Next+49>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x667ad0           6716112                r8  0x4089000000000000 4650248090236747776  * rip    0x7ff73abe14b5     <main.main_Next+54>
  rbx 0x7ff73acfb04a     140699820339274      * r9  0x4050000000000000 4634204016564240384    eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669100           6721792                cs     0x33               51
  rdx 0x408b800000000000 4650951777678524416    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4081800000000000    0x4040000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4050, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4050, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40500000, 0x0, 0x0}, v2_double = {0x4050000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x50, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4050, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40500000, 0x0, 0x0}, v2_int64 = {0x4050000000000000, 0x0}, uint128 = 0x4050000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4050000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4050000000000000`. `rip` was `0x7ff73abe14b0` and is now `0x7ff73abe14b5`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 112, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b5 <main.main_Next+54>:    call   0x7ff73acf9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14ba     <main.main_Next+59>
  rbx 0x7ff73acfb04a     140699820339274      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_double = {0x3e2de6dfcd935d38, 0x0}, v16_int8 = {0x38, 0x5d, 0x93, 0xcd, 0xdf, 0xe6, 0x2d, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_int64 = {0x3e2de6dfcd935d38, 0x0}, uint128 = 0x3e2de6dfcd935d38}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_double = {0x3e2de6dfcd935d38, 0x0}, v16_int8 = {0x38, 0x5d, 0x93, 0xcd, 0xdf, 0xe6, 0x2d, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5d38, 0xcd93, 0xe6df, 0x3e2d, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcd935d38, 0x3e2de6df, 0x0, 0x0}, v2_int64 = {0x3e2de6dfcd935d38, 0x0}, uint128 = 0x3e2de6dfcd935d38}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x667ad0` and is now `0x18`. `rcx` was `0x7ff73acfb017` and is now `0x5ffda0`. `rdx` was `0x408b800000000000` and is now `0x10000`. `r8` was `0x4089000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4050000000000000` and is now `0x2042`. `r10` was `0x669100` and is now `0x5ff870`. `rip` was `0x7ff73abe14b5` and is now `0x7ff73abe14ba`. The instruction is 5 bytes long (`e8 16 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 72 of 112, line 81: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff73abe14ba <main.main_Next+59>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14be     <main.main_Next+63>
* rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `rbx` held `0x7ff73acfb04a`. The processor calculates 0x7ff73acfb04a + 8 = 0x7ff73acfb052 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff73acfb04a` and is now `0x7ff73acfb052`. `rip` was `0x7ff73abe14ba` and is now `0x7ff73abe14be`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 112, line 82: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff73abe14be <main.main_Next+63>:    lea    rax,[rip+0x119b9d]        # 0x7ff73acfb062 <Places_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c5     <main.main_Next+70>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb062` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff73acfb062`. `rip` was `0x7ff73abe14be` and is now `0x7ff73abe14c5`. The instruction is 7 bytes long (`48 8d 05 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 112, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c5 <main.main_Next+70>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c8     <main.main_Next+73>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff73acfb052`, with `rax`, which holds `0x7ff73acfb062`. Secretly it subtracts: 0x7ff73acfb052 − 0x7ff73acfb062 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73abe14c5` and is now `0x7ff73abe14c8`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 112, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c8 <main.main_Next+73>:    jb     0x7ff73abe147f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe147f     <main.main_Next>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73abe14c8` and is now `0x7ff73abe147f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 112, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff73abe147f <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb052
0x7ff73acfb052 <Places+32>:    0x00    0x00    0x9e    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1483     <main.main_Next+4>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb052
0x7ff73acfb052 <Places+32>:    0x00    0x00    0x9e    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x449e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x449e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x449e0000, 0x0, 0x0, 0x0}, v2_double = {0x449e0000, 0x0}, v16_int8 = {0x0, 0x0, 0x9e, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x449e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x449e0000, 0x0, 0x0, 0x0}, v2_int64 = {0x449e0000, 0x0}, uint128 = 0x449e0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb052`. That is the address: `0x7ff73acfb052`. That is the place that we call `Places+32`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 1264. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe147f` and is now `0x7ff73abe1483`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb052` (`Places+32`): `00 00 9e 44`. The lowest byte stands first. Reading does not change them. As a float that is 1264.

#### Step 77 of 112, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff73abe1483 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb056
0x7ff73acfb056 <Places+36>:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1488     <main.main_Next+9>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb056
0x7ff73acfb056 <Places+36>:    0x00    0x00    0x80    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43800000, 0x0, 0x0, 0x0}, v2_double = {0x43800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43800000, 0x0, 0x0, 0x0}, v2_int64 = {0x43800000, 0x0}, uint128 = 0x43800000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb052`. It calculates `rbx+0x4` and gets `0x7ff73acfb056`. That is the place that we call `Places+36`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 256. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe1483` and is now `0x7ff73abe1488`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb056` (`Places+36`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 78 of 112, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x7ff73abe1488 <main.main_Next+9>:    call   0x7ff73abe2152 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x667b08           6716168                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe148d     <main.main_Next+14>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x666b2e           6712110              * r10 0x669310           6722320                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667ad0           6716112                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46000000, 0x0, 0x0, 0x0}, v2_double = {0x46000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46000000, 0x0, 0x0, 0x0}, v2_int64 = {0x46000000, 0x0}, uint128 = 0x46000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6716168 (in hex `0x667b08`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73acfb062` and is now `0x667b08`. `rcx` was `0x5ffda0` and is now `0x666b2e`. `r10` was `0x5ff870` and is now `0x669310`. `rip` was `0x7ff73abe1488` and is now `0x7ff73abe148d`. The instruction is 5 bytes long (`e8 c5 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 112, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x7ff73abe148d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1490     <main.main_Next+17>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x666b2e           6712110                r10 0x669310           6722320                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 6716168 (in hex `0x667b08`). Before, `r12` held `0x667ad0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x667ad0` and is now `0x667b08`. `rip` was `0x7ff73abe148d` and is now `0x7ff73abe1490`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 112, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe1490 <main.main_Next+17>:    lea    rcx,[rip+0x119b80]        # 0x7ff73acfb017 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1497     <main.main_Next+24>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb017     140699820339223        r10 0x669310           6722320                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb017` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x666b2e` and is now `0x7ff73acfb017`. `rip` was `0x7ff73abe1490` and is now `0x7ff73abe1497`. The instruction is 7 bytes long (`48 8d 0d 80 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 112, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe1497 <main.main_Next+24>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb052
0x7ff73acfb052 <Places+32>:    0x00    0x00    0x9e    0x44
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe149b     <main.main_Next+28>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669310           6722320                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb052
0x7ff73acfb052 <Places+32>:    0x00    0x00    0x9e    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x4093c000, 0x0, 0x0}, v2_double = {0x4093c00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc0, 0x93, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x4093c000, 0x0, 0x0}, v2_int64 = {0x4093c00000000000, 0x0}, uint128 = 0x4093c00000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb052`. That is the address: `0x7ff73acfb052`. That is the place that we call `Places+32`. It makes a double (8 bytes) from the float 1264. The result is 1264. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe1497` and is now `0x7ff73abe149b`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb052` (`Places+32`): `00 00 9e 44`. The lowest byte stands first. Reading does not change them. As a float that is 1264.

#### Step 82 of 112, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe149b <main.main_Next+28>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a0     <main.main_Next+33>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669310           6722320                cs     0x33               51
* rdx 0x4093c00000000000 4653273946236387328    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x4093c000, 0x0, 0x0}, v2_double = {0x4093c00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc0, 0x93, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xc000, 0x4093, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x4093c000, 0x0, 0x0}, v2_int64 = {0x4093c00000000000, 0x0}, uint128 = 0x4093c00000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4093c00000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4093c00000000000`. `rip` was `0x7ff73abe149b` and is now `0x7ff73abe14a0`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 112, line 76: `cvtss2sd xmm2, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a0 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb056
0x7ff73acfb056 <Places+36>:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a5     <main.main_Next+38>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669310           6722320                cs     0x33               51
  rdx 0x4093c00000000000 4653273946236387328    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb056
0x7ff73acfb056 <Places+36>:    0x00    0x00    0x80    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40700000, 0x0, 0x0}, v2_double = {0x4070000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40700000, 0x0, 0x0}, v2_int64 = {0x4070000000000000, 0x0}, uint128 = 0x4070000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb052`. It calculates `rbx+0x4` and gets `0x7ff73acfb056`. That is the place that we call `Places+36`. It makes a double (8 bytes) from the float 256. The result is 256. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14a0` and is now `0x7ff73abe14a5`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb056` (`Places+36`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 84 of 112, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a5 <main.main_Next+38>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168              * r8  0x4070000000000000 4643211215818981376  * rip    0x7ff73abe14aa     <main.main_Next+43>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669310           6722320                cs     0x33               51
  rdx 0x4093c00000000000 4653273946236387328    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40700000, 0x0, 0x0}, v2_double = {0x4070000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40700000, 0x0, 0x0}, v2_int64 = {0x4070000000000000, 0x0}, uint128 = 0x4070000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4070000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4070000000000000`. `rip` was `0x7ff73abe14a5` and is now `0x7ff73abe14aa`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 112, line 78: `cvtss2sd xmm3, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14aa <main.main_Next+43>:    cvtss2sd xmm3,DWORD PTR [r12]
(gdb) x/4xb 0x667b08
0x667b08:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168                r8  0x4070000000000000 4643211215818981376  * rip    0x7ff73abe14b0     <main.main_Next+49>
  rbx 0x7ff73acfb052     140699820339282        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669310           6722320                cs     0x33               51
  rdx 0x4093c00000000000 4653273946236387328    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x667b08
0x667b08:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40580000, 0x0, 0x0}, v2_double = {0x4058000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40580000, 0x0, 0x0}, v2_int64 = {0x4058000000000000, 0x0}, uint128 = 0x4058000000000000}
```

- **What:** First the processor works out the address. `r12` holds 6716168 (in hex `0x667b08`). That is the address: `0x667b08`. It makes a double (8 bytes) from the float 96. The result is 96. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14aa` and is now `0x7ff73abe14b0`. The instruction is 6 bytes long (`f3 41 0f 5a 1c 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x667b08`: `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 86 of 112, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b0 <main.main_Next+49>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x667b08           6716168                r8  0x4070000000000000 4643211215818981376  * rip    0x7ff73abe14b5     <main.main_Next+54>
  rbx 0x7ff73acfb052     140699820339282      * r9  0x4058000000000000 4636455816377925632    eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669310           6722320                cs     0x33               51
  rdx 0x4093c00000000000 4653273946236387328    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x408b800000000000
0x5ffe60:    0x4089000000000000    0x4050000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40580000, 0x0, 0x0}, v2_double = {0x4058000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40580000, 0x0, 0x0}, v2_int64 = {0x4058000000000000, 0x0}, uint128 = 0x4058000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4058000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4058000000000000`. `rip` was `0x7ff73abe14b0` and is now `0x7ff73abe14b5`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 112, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b5 <main.main_Next+54>:    call   0x7ff73acf9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14ba     <main.main_Next+59>
  rbx 0x7ff73acfb052     140699820339282      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3972, 0xef90, 0xda6f, 0x3e42, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3972, 0xef90, 0xda6f, 0x3e42, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xef903972, 0x3e42da6f, 0x0, 0x0}, v2_double = {0x3e42da6fef903972, 0x0}, v16_int8 = {0x72, 0x39, 0x90, 0xef, 0x6f, 0xda, 0x42, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3972, 0xef90, 0xda6f, 0x3e42, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xef903972, 0x3e42da6f, 0x0, 0x0}, v2_int64 = {0x3e42da6fef903972, 0x0}, uint128 = 0x3e42da6fef903972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x667b08` and is now `0x18`. `rcx` was `0x7ff73acfb017` and is now `0x5ffda0`. `rdx` was `0x4093c00000000000` and is now `0x10000`. `r8` was `0x4070000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4058000000000000` and is now `0x2042`. `r10` was `0x669310` and is now `0x5ff870`. `rip` was `0x7ff73abe14b5` and is now `0x7ff73abe14ba`. The instruction is 5 bytes long (`e8 16 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 112, line 81: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff73abe14ba <main.main_Next+59>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14be     <main.main_Next+63>
* rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `rbx` held `0x7ff73acfb052`. The processor calculates 0x7ff73acfb052 + 8 = 0x7ff73acfb05a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff73acfb052` and is now `0x7ff73acfb05a`. `rip` was `0x7ff73abe14ba` and is now `0x7ff73abe14be`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 112, line 82: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff73abe14be <main.main_Next+63>:    lea    rax,[rip+0x119b9d]        # 0x7ff73acfb062 <Places_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c5     <main.main_Next+70>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb062` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff73acfb062`. `rip` was `0x7ff73abe14be` and is now `0x7ff73abe14c5`. The instruction is 7 bytes long (`48 8d 05 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 112, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c5 <main.main_Next+70>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c8     <main.main_Next+73>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff73acfb05a`, with `rax`, which holds `0x7ff73acfb062`. Secretly it subtracts: 0x7ff73acfb05a − 0x7ff73acfb062 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73abe14c5` and is now `0x7ff73abe14c8`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 112, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c8 <main.main_Next+73>:    jb     0x7ff73abe147f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe147f     <main.main_Next>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff73abe14c8` and is now `0x7ff73abe147f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 112, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x7ff73abe147f <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb05a
0x7ff73acfb05a <Places+40>:    0x00    0x80    0xbb    0x44
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1483     <main.main_Next+4>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb05a
0x7ff73acfb05a <Places+40>:    0x00    0x80    0xbb    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8000, 0x44bb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x44bb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44bb8000, 0x0, 0x0, 0x0}, v2_double = {0x44bb8000, 0x0}, v16_int8 = {0x0, 0x80, 0xbb, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x44bb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44bb8000, 0x0, 0x0, 0x0}, v2_int64 = {0x44bb8000, 0x0}, uint128 = 0x44bb8000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb05a`. That is the address: `0x7ff73acfb05a`. That is the place that we call `Places+40`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 1500. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe147f` and is now `0x7ff73abe1483`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb05a` (`Places+40`): `00 80 bb 44`. The lowest byte stands first. Reading does not change them. As a float that is 1500.

#### Step 93 of 112, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x7ff73abe1483 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb05e
0x7ff73acfb05e <Places+44>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1488     <main.main_Next+9>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb05e
0x7ff73acfb05e <Places+44>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb05a`. It calculates `rbx+0x4` and gets `0x7ff73acfb05e`. That is the place that we call `Places+44`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff73abe1483` and is now `0x7ff73abe1488`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb05e` (`Places+44`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 94 of 112, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x7ff73abe1488 <main.main_Next+9>:    call   0x7ff73abe2152 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x667b40           6716224                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe148d     <main.main_Next+14>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x666a56           6711894              * r10 0x669460           6722656                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b08           6716168                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc4c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc4c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc4c00000, 0x0, 0x0, 0x0}, v2_double = {0xc4c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc4c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc4c00000, 0x0, 0x0, 0x0}, v2_int64 = {0xc4c00000, 0x0}, uint128 = 0xc4c00000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 6716224 (in hex `0x667b40`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff73acfb062` and is now `0x667b40`. `rcx` was `0x5ffda0` and is now `0x666a56`. `r10` was `0x5ff870` and is now `0x669460`. `rip` was `0x7ff73abe1488` and is now `0x7ff73abe148d`. The instruction is 5 bytes long (`e8 c5 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 112, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x7ff73abe148d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1490     <main.main_Next+17>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x666a56           6711894                r10 0x669460           6722656                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is 6716224 (in hex `0x667b40`). Before, `r12` held `0x667b08`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x667b08` and is now `0x667b40`. `rip` was `0x7ff73abe148d` and is now `0x7ff73abe1490`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 112, line 73: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe1490 <main.main_Next+17>:    lea    rcx,[rip+0x119b80]        # 0x7ff73acfb017 <Form>
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe1497     <main.main_Next+24>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x7ff73acfb017     140699820339223        r10 0x669460           6722656                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb017` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x666a56` and is now `0x7ff73acfb017`. `rip` was `0x7ff73abe1490` and is now `0x7ff73abe1497`. The instruction is 7 bytes long (`48 8d 0d 80 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 112, line 74: `cvtss2sd xmm1, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe1497 <main.main_Next+24>:    cvtss2sd xmm1,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff73acfb05a
0x7ff73acfb05a <Places+40>:    0x00    0x80    0xbb    0x44
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe149b     <main.main_Next+28>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669460           6722656                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb05a
0x7ff73acfb05a <Places+40>:    0x00    0x80    0xbb    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40977000, 0x0, 0x0}, v2_double = {0x4097700000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x97, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40977000, 0x0, 0x0}, v2_int64 = {0x4097700000000000, 0x0}, uint128 = 0x4097700000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb05a`. That is the address: `0x7ff73acfb05a`. That is the place that we call `Places+40`. It makes a double (8 bytes) from the float 1500. The result is 1500. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe1497` and is now `0x7ff73abe149b`. The instruction is 4 bytes long (`f3 0f 5a 0b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb05a` (`Places+40`): `00 80 bb 44`. The lowest byte stands first. Reading does not change them. As a float that is 1500.

#### Step 98 of 112, line 75: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe149b <main.main_Next+28>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a0     <main.main_Next+33>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669460           6722656                cs     0x33               51
* rdx 0x4097700000000000 4654311885213007872    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40977000, 0x0, 0x0}, v2_double = {0x4097700000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x97, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7000, 0x4097, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40977000, 0x0, 0x0}, v2_int64 = {0x4097700000000000, 0x0}, uint128 = 0x4097700000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4097700000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4097700000000000`. `rip` was `0x7ff73abe149b` and is now `0x7ff73abe14a0`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 112, line 76: `cvtss2sd xmm2, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a0 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x7ff73acfb05e
0x7ff73acfb05e <Places+44>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14a5     <main.main_Next+38>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669460           6722656                cs     0x33               51
  rdx 0x4097700000000000 4654311885213007872    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x7ff73acfb05e
0x7ff73acfb05e <Places+44>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40690000, 0x0, 0x0}, v2_double = {0x4069000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x69, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40690000, 0x0, 0x0}, v2_int64 = {0x4069000000000000, 0x0}, uint128 = 0x4069000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff73acfb05a`. It calculates `rbx+0x4` and gets `0x7ff73acfb05e`. That is the place that we call `Places+44`. It makes a double (8 bytes) from the float 200. The result is 200. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14a0` and is now `0x7ff73abe14a5`. The instruction is 5 bytes long (`f3 0f 5a 53 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff73acfb05e` (`Places+44`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 100 of 112, line 77: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14a5 <main.main_Next+38>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224              * r8  0x4069000000000000 4641240890982006784  * rip    0x7ff73abe14aa     <main.main_Next+43>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669460           6722656                cs     0x33               51
  rdx 0x4097700000000000 4654311885213007872    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40690000, 0x0, 0x0}, v2_double = {0x4069000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x69, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4069, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40690000, 0x0, 0x0}, v2_int64 = {0x4069000000000000, 0x0}, uint128 = 0x4069000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x4069000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x4069000000000000`. `rip` was `0x7ff73abe14a5` and is now `0x7ff73abe14aa`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 112, line 78: `cvtss2sd xmm3, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff73abe14aa <main.main_Next+43>:    cvtss2sd xmm3,DWORD PTR [r12]
(gdb) x/4xb 0x667b40
0x667b40:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224                r8  0x4069000000000000 4641240890982006784  * rip    0x7ff73abe14b0     <main.main_Next+49>
  rbx 0x7ff73acfb05a     140699820339290        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669460           6722656                cs     0x33               51
  rdx 0x4097700000000000 4654311885213007872    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) x/4xb 0x667b40
0x667b40:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40580000, 0x0, 0x0}, v2_double = {0x4058000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40580000, 0x0, 0x0}, v2_int64 = {0x4058000000000000, 0x0}, uint128 = 0x4058000000000000}
```

- **What:** First the processor works out the address. `r12` holds 6716224 (in hex `0x667b40`). That is the address: `0x667b40`. It makes a double (8 bytes) from the float 96. The result is 96. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff73abe14aa` and is now `0x7ff73abe14b0`. The instruction is 6 bytes long (`f3 41 0f 5a 1c 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x667b40`: `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 102 of 112, line 79: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b0 <main.main_Next+49>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x667b40           6716224                r8  0x4069000000000000 4641240890982006784  * rip    0x7ff73abe14b5     <main.main_Next+54>
  rbx 0x7ff73acfb05a     140699820339290      * r9  0x4058000000000000 4636455816377925632    eflags 0x206              [ PF IF ]
  rcx 0x7ff73acfb017     140699820339223        r10 0x669460           6722656                cs     0x33               51
  rdx 0x4097700000000000 4654311885213007872    r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4093c00000000000
0x5ffe60:    0x4070000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40580000, 0x0, 0x0}, v2_double = {0x4058000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40580000, 0x0, 0x0}, v2_int64 = {0x4058000000000000, 0x0}, uint128 = 0x4058000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x4058000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x4058000000000000`. `rip` was `0x7ff73abe14b0` and is now `0x7ff73abe14b5`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 112, line 80: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff73abe14b5 <main.main_Next+54>:    call   0x7ff73acf9bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14ba     <main.main_Next+59>
  rbx 0x7ff73acfb05a     140699820339290      * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4097700000000000
0x5ffe60:    0x4069000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3972, 0xef90, 0xda6f, 0x3e42, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3972, 0xef90, 0xda6f, 0x3e42, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xef903972, 0x3e42da6f, 0x0, 0x0}, v2_double = {0x3e42da6fef903972, 0x0}, v16_int8 = {0x72, 0x39, 0x90, 0xef, 0x6f, 0xda, 0x42, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3972, 0xef90, 0xda6f, 0x3e42, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xef903972, 0x3e42da6f, 0x0, 0x0}, v2_int64 = {0x3e42da6fef903972, 0x0}, uint128 = 0x3e42da6fef903972}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x667b40` and is now `0x18`. `rcx` was `0x7ff73acfb017` and is now `0x5ffda0`. `rdx` was `0x4097700000000000` and is now `0x10000`. `r8` was `0x4069000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x4058000000000000` and is now `0x2042`. `r10` was `0x669460` and is now `0x5ff870`. `rip` was `0x7ff73abe14b5` and is now `0x7ff73abe14ba`. The instruction is 5 bytes long (`e8 16 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 104 of 112, line 81: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x7ff73abe14ba <main.main_Next+59>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14be     <main.main_Next+63>
* rbx 0x7ff73acfb062     140699820339298        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4097700000000000
0x5ffe60:    0x4069000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `rbx` held `0x7ff73acfb05a`. The processor calculates 0x7ff73acfb05a + 8 = 0x7ff73acfb062 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff73acfb05a` and is now `0x7ff73acfb062`. `rip` was `0x7ff73abe14ba` and is now `0x7ff73abe14be`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 112, line 82: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff73abe14be <main.main_Next+63>:    lea    rax,[rip+0x119b9d]        # 0x7ff73acfb062 <Places_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c5     <main.main_Next+70>
  rbx 0x7ff73acfb062     140699820339298        r9  0x2042             8258                   eflags 0x212              [ AF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4097700000000000
0x5ffe60:    0x4069000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff73acfb062` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff73acfb062`. `rip` was `0x7ff73abe14be` and is now `0x7ff73abe14c5`. The instruction is 7 bytes long (`48 8d 05 9d 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 112, line 83: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c5 <main.main_Next+70>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14c8     <main.main_Next+73>
  rbx 0x7ff73acfb062     140699820339298        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4097700000000000
0x5ffe60:    0x4069000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff73acfb062`, with `rax`, which holds `0x7ff73acfb062`. Secretly it subtracts: 0x7ff73acfb062 − 0x7ff73acfb062 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff73abe14c5` and is now `0x7ff73abe14c8`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 112, line 84: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff73abe14c8 <main.main_Next+73>:    jb     0x7ff73abe147f <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff73acfb062     140699820339298        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14ca     <main.main_Pop_Regi…
  rbx 0x7ff73acfb062     140699820339298        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4097700000000000
0x5ffe60:    0x4069000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff73abe14c8` and is now `0x7ff73abe14ca`. The instruction is 2 bytes long (`72 b5`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 112, line 86: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff73abe14ca <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14cc     <main.main_Pop_Regi…
  rbx 0x7ff73acfb062     140699820339298        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff73af73490    0x4097700000000000
0x5ffe60:    0x4069000000000000    0x4058000000000000
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 986689634 (in hex `0x3acfb062`).
- **Registers:**  `rax` was `0x7ff73acfb062` and is now `0x0`. `rip` was `0x7ff73abe14ca` and is now `0x7ff73abe14cc`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 112, line 87: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff73abe14cc <main.main_Pop_Registers+2>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14d0     <main.main_Pop_Regi…
  rbx 0x7ff73acfb062     140699820339298        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x667b40           6716224                ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff73af73490
0x5ffe88:    0x00007ff73abe10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73acf8100    0x00000000005ffedc
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 40 = 6291064 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe78`. `rip` was `0x7ff73abe14cc` and is now `0x7ff73abe14d0`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 110 of 112, line 88: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73abe14d0 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14d2     <main.main_Pop_Regi…
  rbx 0x7ff73acfb062     140699820339298        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff73af73490    0x00007ff73abe10c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73acf8100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x667b40` and is now `0x1`. `rip` was `0x7ff73abe14d0` and is now `0x7ff73abe14d2`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 111 of 112, line 89: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff73abe14d2 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe14d3     <main.main_Pop_Regi…
* rbx 0x7ff73af73490     140699822929040        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff73abe10c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff73acf8100    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff73af73490`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x7ff73acfb062` and is now `0x7ff73af73490`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff73abe14d2` and is now `0x7ff73abe14d3`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `90 34 f7 3a f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 112 of 112, line 90: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff73abe14d3 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff73abe10c9     <__tmainCRTStartup+…
  rbx 0x7ff73af73490     140699822929040        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x658a60           6654560                es     0x2b               43
  rbp 0x7ff73af73498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6585f0           6653424                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff73acf8100
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff73abe10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff73abe14d3` and is now `0x7ff73abe10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 be 3a f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `rooms.asm`: the source code

```nasm
;
; FILE: rooms.asm
;
; DESCRIPTION:
; The whole map with floors and ceilings.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Rooms", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        600.0, 60.0, 56.0                                   ; X, Y and height
  dd        35.0                                                ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Flies through the finished rooms.
;
; @details Walls, floors and ceilings come from the map alone.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  lea       rcx, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rcx, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rcx, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rcx, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rcx, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       ecx, KEY_LEFT                                       ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       ecx, KEY_RIGHT                                      ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       ecx, KEY_UP                                         ; load the key
  call      IsKeyDown                                           ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`         | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`           | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern Draw_Floors`            | `Draw_Floors` is not in this file. The linker finds it in another file. |
| 19       | `extern Draw_Walls`             | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 20       | `extern Eye`                    | `Eye` is not in this file. The linker finds it in a library. |
| 21       | `extern Eye_Angle`              | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 22       | `extern IsKeyDown`              | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 23       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Map`               | `Load_Map` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Pictures`          | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 26       | `extern Make_Floors`            | `Make_Floors` is not in this file. The linker finds it in another file. |
| 27       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 29       | `extern Set_View`               | `Set_View` is not in this file. The linker finds it in another file. |
| 30       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 31       | `extern Start_View`             | `Start_View` is not in this file. The linker finds it in another file. |
| 32       | `extern Step`                   | `Step` is not in this file. The linker finds it in a library. |
| 33       | `extern Stop_View`              | `Stop_View` is not in this file. The linker finds it in another file. |
| 34       | `extern To_Front`               | `To_Front` is not in this file. The linker finds it in a library. |
| 36       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 38       | `KEY_RIGHT equ 262`             | It gives a number a name: `KEY_RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 39       | `KEY_LEFT equ 263`              | It gives a number a name: `KEY_LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 40       | `KEY_UP equ 265`                | It gives a number a name: `KEY_UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 46       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 47       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 48       | `db "Rooms", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 50       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 52       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 54       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 56       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 57       | `Start_Eye:`                    | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 58       | `dd 600.0, 60.0, 56.0`          | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 59       | `dd 35.0`                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Turn_Speed:`                   | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 61       | `dd 90.0`                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 62       | `Fly_Speed:`                    | A name for the memory that follows. In the code, `Fly_Speed` is the address of its first byte, and `[Fly_Speed]` is what lies there. |
| 63       | `dd 200.0`                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 69       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 79       | `main:`                         | The function `main` begins here. What it does: Flies through the finished rooms. |
| 80       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 81       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 82       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 84       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 88       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 90       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 91       | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `call Load_Map`                 | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 93       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 94       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 95       | `call Make_Floors`              | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 96       | `call Load_Pictures`            | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 97       | `movups xmm0, [Start_Eye]`      | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 98       | `movups [Eye], xmm0`            | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 99       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 100      | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 101      | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 102      | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 103      | `mov ecx, KEY_LEFT`             | It puts the number `KEY_LEFT` (that is 263) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 104      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 105      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 106      | `jz .main_Right`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Right`. If no, it simply goes on with the next line. |
| 107      | `movss xmm0, [Turn_Speed]`      | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 108      | `mulss xmm0, [Step]`            | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 109      | `movss xmm1, [Eye_Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 110      | `addss xmm1, xmm0`              | It adds the number in `xmm0` to `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 111      | `movss [Eye_Angle], xmm1`       | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 112      | `.main_Right:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Right`. |
| 113      | `mov ecx, KEY_RIGHT`            | It puts the number `KEY_RIGHT` (that is 262) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 114      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 115      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 116      | `jz .main_Fly`                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fly`. If no, it simply goes on with the next line. |
| 117      | `movss xmm0, [Turn_Speed]`      | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 118      | `mulss xmm0, [Step]`            | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 119      | `movss xmm1, [Eye_Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 120      | `subss xmm1, xmm0`              | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 121      | `movss [Eye_Angle], xmm1`       | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 122      | `.main_Fly:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fly`. |
| 123      | `mov ecx, KEY_UP`               | It puts the number `KEY_UP` (that is 265) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 124      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 125      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 126      | `jz .main_World`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_World`. If no, it simply goes on with the next line. |
| 127      | `movss xmm2, [Fly_Speed]`       | It reads a float (4 bytes) from the memory at the place that is called `Fly_Speed` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 128      | `mulss xmm2, [Step]`            | It multiplies `xmm2` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm2`. No flag changes. |
| 129      | `movss xmm0, [To_Front]`        | It reads a float (4 bytes) from the memory at the place that is called `To_Front` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 130      | `mulss xmm0, xmm2`              | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 131      | `addss xmm0, [Eye]`             | It adds the number in memory at the place that is called `Eye` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 132      | `movss [Eye], xmm0`             | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 133      | `movss xmm0, [To_Front+4]`      | It reads a float (4 bytes) from the memory at the address of `To_Front` plus 4 into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 134      | `mulss xmm0, xmm2`              | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 135      | `addss xmm0, [Eye+4]`           | It adds the number in memory at the address of `Eye` plus 4 to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 136      | `movss [Eye+4], xmm0`           | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 137      | `.main_World:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_World`. |
| 138      | `call Set_View`                 | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 139      | `call Start_View`               | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 140      | `call Draw_Walls`               | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 141      | `call Draw_Floors`              | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 142      | `call Stop_View`                | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 143      | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 144      | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 145      | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 146      | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 147      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 148      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 149      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 150      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `rooms` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK084
PS> ..\engine\build.ps1 rooms
Built: rooms.exe
PS> gdb -q .\rooms.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6cccf1450 in main ()
(gdb) x/i $rip
=> 0x7ff6cccf1450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 84 rooms
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 92, line 81: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6cd0835d0     140697978549712        r8  0x73fbb0           7601072              * rip    0x7ff6cccf1454     <main+4>
  rbx 0x7ff6cd083490     140697978549392        r9  0x739f48           7577416                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x406ad6f3901      4426726062337          cs     0x33               51
  rdx 0x738de0           7572960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6cccf1450` and is now `0x7ff6cccf1454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 92, line 82: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff6cce0b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6cd0835d0     140697978549712        r8  0x73fbb0           7601072              * rip    0x7ff6cccf145b     <main+11>
  rbx 0x7ff6cd083490     140697978549392        r9  0x739f48           7577416                eflags 0x206              [ PF IF ]
* rcx 0x7ff6cce0b000     140697975959552        r10 0x406ad6f3901      4426726062337          cs     0x33               51
  rdx 0x738de0           7572960                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6cce0b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6cce0b000`. `rip` was `0x7ff6cccf1454` and is now `0x7ff6cccf145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 92, line 83: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6cccf145b <main+11>:    call   0x7ff6cccf3840 <Open_Screen>
(gdb) nexti
[New Thread 1192.0x1b74]
[New Thread 1192.0xfdc]
[New Thread 1192.0x1de4]
[New Thread 1192.0x5890]
[Thread 1192.0x5890 exited with code 0]
[New Thread 1192.0x1eb4]
[New Thread 1192.0x6600]
[New Thread 1192.0x16cc]
[New Thread 1192.0xf4]
[Thread 1192.0xf4 exited with code 0]
[Thread 1192.0x1eb4 exited with code 1]
[New Thread 1192.0x5c18]
[New Thread 1192.0x6784]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6cccf1460     <main+16>
  rbx 0x7ff6cd083490     140697978549392      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x38, 0x2d, 0x66, 0x6c, 0x6f, 0x6f, 0x72}, v8_half = {0x35, 0x38, 0x2d, 0x66, 0x6c, 0x6f, 0x6f, 0x72}, v4_float = {0x380035, 0x66002d, 0x6f006c, 0x72006f}, v2_double = {0x66002d00380035, 0x72006f006f006c}, v16_int8 = {0x35, 0x0, 0x38, 0x0, 0x2d, 0x0, 0x66, 0x0, 0x6c, 0x0, 0x6f, 0x0, 0x6f, 0x0, 0x72, 0x0}, v8_int16 = {0x35, 0x38, 0x2d, 0x66, 0x6c, 0x6f, 0x6f, 0x72}, v4_int32 = {0x380035, 0x66002d, 0x6f006c, 0x72006f}, v2_int64 = {0x66002d00380035, 0x72006f006f006c}, uint128 = 0x72006f006f006c0066002d00380035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6cd0835d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff6cce0b000` and is now `0x3c`. `rdx` was `0x738de0` and is now `0x71c18690`. `r8` was `0x73fbb0` and is now `0xe3830d20`. `r9` was `0x739f48` and is now `0xbeeb8da01859f727`. `r10` was `0x406ad6f3901` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6cccf145b` and is now `0x7ff6cccf1460`. The instruction is 5 bytes long (`e8 e0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 92, line 84: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1460 <main+16>:    lea    rcx,[rip+0x119b9f]        # 0x7ff6cce0b006 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6cccf1467     <main+23>
  rbx 0x7ff6cd083490     140697978549392        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff6cce0b006     140697975959558        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6cce0b006` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff6cce0b006`. `rip` was `0x7ff6cccf1460` and is now `0x7ff6cccf1467`. The instruction is 7 bytes long (`48 8d 0d 9f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 92, line 85: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1467 <main+23>:    call   0x7ff6cccf4afc <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf146c     <main+28>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd06461          214983777            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff6cce0b006` and is now `0xcd06461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff6cccf1467` and is now `0x7ff6cccf146c`. The instruction is 5 bytes long (`e8 90 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 92, line 86: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6cccf146c <main+28>:    lea    rcx,[rip+0x119ba9]        # 0x7ff6cce0b01c <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1473     <main+35>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6cce0b01c     140697975959580        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6cce0b01c` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd06461` and is now `0x7ff6cce0b01c`. `rip` was `0x7ff6cccf146c` and is now `0x7ff6cccf1473`. The instruction is 7 bytes long (`48 8d 0d a9 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 92, line 87: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1473 <main+35>:    call   0x7ff6cccf4afc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1478     <main+40>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x11155914         286611732              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6cce0b01c` and is now `0x11155914`. `rip` was `0x7ff6cccf1473` and is now `0x7ff6cccf1478`. The instruction is 5 bytes long (`e8 84 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 92, line 88: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1478 <main+40>:    lea    rcx,[rip+0x119bae]        # 0x7ff6cce0b02d <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf147f     <main+47>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6cce0b02d     140697975959597        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6cce0b02d` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x11155914` and is now `0x7ff6cce0b02d`. `rip` was `0x7ff6cccf1478` and is now `0x7ff6cccf147f`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 92, line 89: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff6cccf147f <main+47>:    call   0x7ff6cccf4afc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1484     <main+52>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9702d98          158346648            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6cce0b02d` and is now `0x9702d98`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff6cccf147f` and is now `0x7ff6cccf1484`. The instruction is 5 bytes long (`e8 78 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 92, line 90: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1484 <main+52>:    call   0x7ff6cccf30c0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1489     <main+57>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba3616c          195256684              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff6ccf00bdc     140697976966108        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9702d98` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba3616c`. `r11` was `0x0` and is now `0x7ff6ccf00bdc`. `rip` was `0x7ff6cccf1484` and is now `0x7ff6cccf1489`. The instruction is 5 bytes long (`e8 37 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 92, line 91: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1489 <main+57>:    lea    rcx,[rip+0x119bae]        # 0x7ff6cce0b03e <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1490     <main+64>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6cce0b03e     140697975959614        r10 0xba3616c          195256684              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6ccf00bdc     140697976966108        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6cce0b03e` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff6cce0b03e`. `rip` was `0x7ff6cccf1489` and is now `0x7ff6cccf1490`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 92, line 92: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1490 <main+64>:    call   0x7ff6cccf301b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1495     <main+69>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x730070           7536752              * eflags 0x202              [ IF ]
* rcx 0x9700fd4          158339028            * r10 0x1                1                      cs     0x33               51
* rdx 0x9702f60          158347104            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6cce0b03e` and is now `0x9700fd4`. `rdx` was `0x10000` and is now `0x9702f60`. `r9` was `0x0` and is now `0x730070`. `r10` was `0xba3616c` and is now `0x1`. `r11` was `0x7ff6ccf00bdc` and is now `0x1`. `rip` was `0x7ff6cccf1490` and is now `0x7ff6cccf1495`. The instruction is 5 bytes long (`e8 86 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 92, line 93: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1497     <main+71>
  rbx 0x7ff6cd083490     140697978549392        r9  0x730070           7536752                eflags 0x202              [ IF ]
  rcx 0x9700fd4          158339028              r10 0x1                1                      cs     0x33               51
  rdx 0x9702f60          158347104              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf1495` and is now `0x7ff6cccf1497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 92, line 94: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1497 <main+71>:    je     0x7ff6cccf159f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf149d     <main+77>
  rbx 0x7ff6cd083490     140697978549392        r9  0x730070           7536752                eflags 0x202              [ IF ]
  rcx 0x9700fd4          158339028              r10 0x1                1                      cs     0x33               51
  rdx 0x9702f60          158347104              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6cccf1497` and is now `0x7ff6cccf149d`. The instruction is 6 bytes long (`0f 84 02 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 92, line 95: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x7ff6cccf149d <main+77>:    call   0x7ff6cccf2540 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14a2     <main+82>
  rbx 0x7ff6cd083490     140697978549392        r9  0x730070           7536752                eflags 0x202              [ IF ]
* rcx 0x84               132                  * r10 0x44200000443c0000 4908923594978623488    cs     0x33               51
* rdx 0x5ff6b0           6289072              * r11 0x7ff6cce80e98     140697976442520        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6000000, 0x0, 0x0, 0x0}, v2_double = {0xc6000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6000000, 0x0}, uint128 = 0xc6000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x443c0000, 0x0, 0x0, 0x0}, v2_double = {0x443c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x443c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x443c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x443c0000, 0x0}, uint128 = 0x443c0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44200000, 0x0, 0x0, 0x0}, v2_double = {0x44200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4420, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44200000, 0x0, 0x0, 0x0}, v2_int64 = {0x44200000, 0x0}, uint128 = 0x44200000}
```

- **What:** It calls a function that we did not write: `Make_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9700fd4` and is now `0x84`. `rdx` was `0x9702f60` and is now `0x5ff6b0`. `r10` was `0x1` and is now `0x44200000443c0000`. `r11` was `0x1` and is now `0x7ff6cce80e98`. `rip` was `0x7ff6cccf149d` and is now `0x7ff6cccf14a2`. The instruction is 5 bytes long (`e8 9e 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 92, line 96: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14a2 <main+82>:    call   0x7ff6cccf351a <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff6cccf14a7     <main+87>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff6cd001164     140697978016100        cs     0x33               51
* rdx 0x7ff6cccf3312     140697974813458      * r11 0x7ff6cd000fe4     140697978015716        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde1, 0x2801, 0x0, 0x0}, v2_double = {0x280100000de1, 0x0}, v16_int8 = {0xe1, 0xd, 0x0, 0x0, 0x1, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde1, 0x2801, 0x0, 0x0}, v2_int64 = {0x280100000de1, 0x0}, uint128 = 0x280100000de1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v8_half = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_float = {0x7b000005, 0x0, 0x3, 0x0}, v2_double = {0x7b000005, 0x3}, v16_int8 = {0x5, 0x0, 0x0, 0x7b, 0x0, 0x0, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_int32 = {0x7b000005, 0x0, 0x3, 0x0}, v2_int64 = {0x7b000005, 0x3}, uint128 = 0x3000000007b000005}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x1, 0x0, 0x0}, v2_double = {0x100000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x1, 0x0, 0x0}, v2_int64 = {0x100000000, 0x0}, uint128 = 0x100000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Load_Pictures`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x323041484345544f`. `rdx` was `0x5ff6b0` and is now `0x7ff6cccf3312`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x730070` and is now `0x80`. `r10` was `0x44200000443c0000` and is now `0x7ff6cd001164`. `r11` was `0x7ff6cce80e98` and is now `0x7ff6cd000fe4`. `rip` was `0x7ff6cccf14a2` and is now `0x7ff6cccf14a7`. The instruction is 5 bytes long (`e8 73 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 92, line 97: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14a7 <main+87>:    movups xmm0,XMMWORD PTR [rip+0x119b96]        # 0x7ff6cce0b044 <Start_Eye>
(gdb) x/16xb 0x7ff6cce0b044
0x7ff6cce0b044 <Start_Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6cce0b04c <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x13               19                   * rip    0x7ff6cccf14ae     <main+94>
  rbx 0x7ff6cd083490     140697978549392        r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x323041484345544f 3616462279400576079    r10 0x7ff6cd001164     140697978016100        cs     0x33               51
  rdx 0x7ff6cccf3312     140697974813458        r11 0x7ff6cd000fe4     140697978015716        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/16xb 0x7ff6cce0b044
0x7ff6cce0b044 <Start_Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6cce0b04c <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cce0b044`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x7ff6cccf14a7` and is now `0x7ff6cccf14ae`. The instruction is 7 bytes long (`0f 10 05 96 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cce0b044` (`Start_Eye`): `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first. Reading does not change them.

#### Step 18 of 92, line 98: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ae <main+94>:    movups XMMWORD PTR [rip+0x324e37],xmm0        # 0x7ff6cd0162ec <Eye>
(gdb) x/16xb 0x7ff6cd0162ec
0x7ff6cd0162ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6cd0162f4 <Eye+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x13               19                   * rip    0x7ff6cccf14b5     <main.main_Next>
  rbx 0x7ff6cd083490     140697978549392        r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x323041484345544f 3616462279400576079    r10 0x7ff6cd001164     140697978016100        cs     0x33               51
  rdx 0x7ff6cccf3312     140697974813458        r11 0x7ff6cd000fe4     140697978015716        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/16xb 0x7ff6cd0162ec
0x7ff6cd0162ec <Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6cd0162f4 <Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162ec`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x7ff6cccf14ae` and is now `0x7ff6cccf14b5`. The instruction is 7 bytes long (`0f 11 05 37 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6cd0162ec` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first.

#### Step 19 of 92, line 100: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14b5 <main.main_Next>:    call   0x7ff6cccf3865 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14ba     <main.main_Next+5>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x1`. `rcx` was `0x323041484345544f` and is now `0x5ffdc0`. `rdx` was `0x7ff6cccf3312` and is now `0x0`. `r8` was `0x13` and is now `0x7ffffffffffffffc`. `r9` was `0x80` and is now `0x10000`. `r10` was `0x7ff6cd001164` and is now `0x0`. `r11` was `0x7ff6cd000fe4` and is now `0x246`. `rip` was `0x7ff6cccf14b5` and is now `0x7ff6cccf14ba`. The instruction is 5 bytes long (`e8 ab 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 92, line 101: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ba <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14bc     <main.main_Next+7>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf14ba` and is now `0x7ff6cccf14bc`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 92, line 102: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14bc <main.main_Next+7>:    je     0x7ff6cccf159f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14c2     <main.main_Next+13>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6cccf14bc` and is now `0x7ff6cccf14c2`. The instruction is 6 bytes long (`0f 84 dd 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 92, line 103: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14c2 <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14c7     <main.main_Next+18>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff6cccf14c2` and is now `0x7ff6cccf14c7`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 92, line 104: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14c7 <main.main_Next+18>:    call   0x7ff6cccf1674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14cc     <main.main_Next+23>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff6cce0b084`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff6cccf14c7` and is now `0x7ff6cccf14cc`. The instruction is 5 bytes long (`e8 a8 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 92, line 105: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14cc <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14ce     <main.main_Next+25>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf14cc` and is now `0x7ff6cccf14ce`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 92, line 106: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ce <main.main_Next+25>:    je     0x7ff6cccf14f4 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14f4     <main.main_Right>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6cccf14ce` and is now `0x7ff6cccf14f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 92, line 113: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14f4 <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14f9     <main.main_Right+5>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff6cccf14f4` and is now `0x7ff6cccf14f9`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 92, line 114: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14f9 <main.main_Right+5>:    call   0x7ff6cccf1674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14fe     <main.main_Right+10>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6cccf14f9` and is now `0x7ff6cccf14fe`. The instruction is 5 bytes long (`e8 76 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 92, line 115: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14fe <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1500     <main.main_Right+12>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf14fe` and is now `0x7ff6cccf1500`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 92, line 116: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1500 <main.main_Right+12>:    je     0x7ff6cccf1526 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1526     <main.main_Fly>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6cccf1500` and is now `0x7ff6cccf1526`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 92, line 123: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1526 <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf152b     <main.main_Fly+5>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff6cccf1526` and is now `0x7ff6cccf152b`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 92, line 124: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf152b <main.main_Fly+5>:    call   0x7ff6cccf1674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1530     <main.main_Fly+10>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6cccf152b` and is now `0x7ff6cccf1530`. The instruction is 5 bytes long (`e8 44 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 92, line 125: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1530 <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1532     <main.main_Fly+12>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf1530` and is now `0x7ff6cccf1532`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 92, line 126: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1532 <main.main_Fly+12>:    je     0x7ff6cccf157c <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf157c     <main.main_World>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6cccf1532` and is now `0x7ff6cccf157c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 92, line 138: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6cccf157c <main.main_World>:    call   0x7ff6cccf45b0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1581     <main.main_World+5>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6cccf157c` and is now `0x7ff6cccf1581`. The instruction is 5 bytes long (`e8 2f 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 92, line 139: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1581 <main.main_World+5>:    call   0x7ff6cccf49b2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9541fc0          156508096            * rip    0x7ff6cccf1586     <main.main_World+10>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9542080          156508288              r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x9542080`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9541fc0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff6cccf1581` and is now `0x7ff6cccf1586`. The instruction is 5 bytes long (`e8 2c 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 92, line 140: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1586 <main.main_World+10>:    call   0x7ff6cccf5077 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6cd07b048     140697978515528      * r8  0x9587990          156793232            * rip    0x7ff6cccf158b     <main.main_World+15>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x9587990          156793232            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x960dfe0          157343712              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff6cd07b048`. `rcx` was `0x9542080` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9541fc0` and is now `0x9587990`. `r9` was `0x0` and is now `0x9587990`. `r10` was `0x7ff6cce0b084` and is now `0x960dfe0`. `rip` was `0x7ff6cccf1586` and is now `0x7ff6cccf158b`. The instruction is 5 bytes long (`e8 ec 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 92, line 141: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff6cccf158b <main.main_World+15>:    call   0x7ff6cccf26bd <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6cd07b048     140697978515528        r8  0x9587990          156793232            * rip    0x7ff6cccf1590     <main.main_World+20>
  rbx 0x7ff6cd083490     140697978549392        r9  0x9587990          156793232              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960dfe0          157343712              cs     0x33               51
* rdx 0x7ff6cd07b048     140697978515528      * r11 0x7ff6cd0763f0     140697978495984        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff6cd07b048`. `r11` was `0x0` and is now `0x7ff6cd0763f0`. `rip` was `0x7ff6cccf158b` and is now `0x7ff6cccf1590`. The instruction is 5 bytes long (`e8 2d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 92, line 142: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1590 <main.main_World+20>:    call   0x7ff6cccf49fe <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x94f7f40          156204864            * rip    0x7ff6cccf1595     <main.main_World+25>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x94fa4e0          156214496            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_double = {0x3f51b4243f51b424, 0x0}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0x24, 0xb4, 0x51, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_int64 = {0x3f51b4243f51b424, 0x0}, uint128 = 0x3f51b4243f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6cd07b048` and is now `0x0`. `rcx` was `0xff` and is now `0x94fa4e0`. `rdx` was `0x7ff6cd07b048` and is now `0x5ffe28`. `r8` was `0x9587990` and is now `0x94f7f40`. `r9` was `0x9587990` and is now `0x0`. `r10` was `0x960dfe0` and is now `0x4`. `r11` was `0x7ff6cd0763f0` and is now `0x5ff9e0`. `rip` was `0x7ff6cccf1590` and is now `0x7ff6cccf1595`. The instruction is 5 bytes long (`e8 69 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 92, line 143: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1595 <main.main_World+25>:    call   0x7ff6cccf38a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6cccf159a     <main.main_World+30>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x774b30           7818032              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x286800           2648064                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x94fa4e0` and is now `0x774b30`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x94f7f40` and is now `0x0`. `r10` was `0x4` and is now `0xc1f0`. `r11` was `0x5ff9e0` and is now `0x286800`. `rip` was `0x7ff6cccf1595` and is now `0x7ff6cccf159a`. The instruction is 5 bytes long (`e8 0a 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 92, line 144: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6cccf159a <main.main_World+30>:    jmp    0x7ff6cccf14b5 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6cccf14b5     <main.main_Next>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x774b30           7818032                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x286800           2648064                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6cccf159a` and is now `0x7ff6cccf14b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 92, line 100: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14b5 <main.main_Next>:    call   0x7ff6cccf3865 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14ba     <main.main_Next+5>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x774b30` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x286800` and is now `0x246`. `rip` was `0x7ff6cccf14b5` and is now `0x7ff6cccf14ba`. The instruction is 5 bytes long (`e8 ab 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 92, line 101: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ba <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14bc     <main.main_Next+7>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf14ba` and is now `0x7ff6cccf14bc`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 92, line 102: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14bc <main.main_Next+7>:    je     0x7ff6cccf159f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14c2     <main.main_Next+13>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6cccf14bc` and is now `0x7ff6cccf14c2`. The instruction is 6 bytes long (`0f 84 dd 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 92, line 103: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14c2 <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14c7     <main.main_Next+18>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff6cccf14c2` and is now `0x7ff6cccf14c7`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 92, line 104: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14c7 <main.main_Next+18>:    call   0x7ff6cccf1674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14cc     <main.main_Next+23>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                    * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff6cce0b084`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff6cccf14c7` and is now `0x7ff6cccf14cc`. The instruction is 5 bytes long (`e8 a8 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 92, line 105: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14cc <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14ce     <main.main_Next+25>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf14cc` and is now `0x7ff6cccf14ce`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 92, line 106: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ce <main.main_Next+25>:    je     0x7ff6cccf14f4 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14f4     <main.main_Right>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6cccf14ce` and is now `0x7ff6cccf14f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 92, line 113: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14f4 <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14f9     <main.main_Right+5>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff6cccf14f4` and is now `0x7ff6cccf14f9`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 92, line 114: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14f9 <main.main_Right+5>:    call   0x7ff6cccf1674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14fe     <main.main_Right+10>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6cccf14f9` and is now `0x7ff6cccf14fe`. The instruction is 5 bytes long (`e8 76 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 92, line 115: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14fe <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1500     <main.main_Right+12>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf14fe` and is now `0x7ff6cccf1500`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 92, line 116: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1500 <main.main_Right+12>:    je     0x7ff6cccf1526 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1526     <main.main_Fly>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6cccf1500` and is now `0x7ff6cccf1526`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 92, line 123: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1526 <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf152b     <main.main_Fly+5>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff6cccf1526` and is now `0x7ff6cccf152b`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 92, line 124: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf152b <main.main_Fly+5>:    call   0x7ff6cccf1674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1530     <main.main_Fly+10>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6cccf152b` and is now `0x7ff6cccf1530`. The instruction is 5 bytes long (`e8 44 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 92, line 125: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1530 <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1532     <main.main_Fly+12>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf1530` and is now `0x7ff6cccf1532`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 92, line 126: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1532 <main.main_Fly+12>:    je     0x7ff6cccf157c <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf157c     <main.main_World>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6cccf1532` and is now `0x7ff6cccf157c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 92, line 138: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6cccf157c <main.main_World>:    call   0x7ff6cccf45b0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1581     <main.main_World+5>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6cccf157c` and is now `0x7ff6cccf1581`. The instruction is 5 bytes long (`e8 2f 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 92, line 139: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1581 <main.main_World+5>:    call   0x7ff6cccf49b2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x94f7f40          156204864            * rip    0x7ff6cccf1586     <main.main_World+10>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x94f8000          156205056              r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_double = {0x3f12d60a3f51b424, 0xc4057a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x5, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc405}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4057a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4057a1800000000}, uint128 = 0xc4057a18000000003f12d60a3f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v8_half = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_float = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_double = {0x3f12d60a3f51b424, 0xc4037a1800000000}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0xa, 0xd6, 0x12, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x18, 0x7a, 0x3, 0xc4}, v8_int16 = {0xb424, 0x3f51, 0xd60a, 0x3f12, 0x0, 0x0, 0x7a18, 0xc403}, v4_int32 = {0x3f51b424, 0x3f12d60a, 0x0, 0xc4037a18}, v2_int64 = {0x3f12d60a3f51b424, 0xc4037a1800000000}, uint128 = 0xc4037a18000000003f12d60a3f51b424}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x94f8000`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x94f7f40`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff6cccf1581` and is now `0x7ff6cccf1586`. The instruction is 5 bytes long (`e8 2c 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 92, line 140: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1586 <main.main_World+10>:    call   0x7ff6cccf5077 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6cd07b048     140697978515528      * r8  0x9587990          156793232            * rip    0x7ff6cccf158b     <main.main_World+15>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x9587990          156793232            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x960dfe0          157343712              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7ff6cd07b048`. `rcx` was `0x94f8000` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x94f7f40` and is now `0x9587990`. `r9` was `0x0` and is now `0x9587990`. `r10` was `0x7ff6cce0b084` and is now `0x960dfe0`. `rip` was `0x7ff6cccf1586` and is now `0x7ff6cccf158b`. The instruction is 5 bytes long (`e8 ec 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 92, line 141: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x7ff6cccf158b <main.main_World+15>:    call   0x7ff6cccf26bd <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x7ff6cd07b048     140697978515528        r8  0x9587990          156793232            * rip    0x7ff6cccf1590     <main.main_World+20>
  rbx 0x7ff6cd083490     140697978549392        r9  0x9587990          156793232              eflags 0x202              [ IF ]
  rcx 0xff               255                    r10 0x960dfe0          157343712              cs     0x33               51
* rdx 0x7ff6cd07b048     140697978515528      * r11 0x7ff6cd0763f0     140697978495984        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdx` was `0x0` and is now `0x7ff6cd07b048`. `r11` was `0x0` and is now `0x7ff6cd0763f0`. `rip` was `0x7ff6cccf158b` and is now `0x7ff6cccf1590`. The instruction is 5 bytes long (`e8 2d 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 92, line 142: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1590 <main.main_World+20>:    call   0x7ff6cccf49fe <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9541fc0          156508096            * rip    0x7ff6cccf1595     <main.main_World+25>
  rbx 0x7ff6cd083490     140697978549392      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x9544560          156517728            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_double = {0x3f51b4243f51b424, 0x0}, v16_int8 = {0x24, 0xb4, 0x51, 0x3f, 0x24, 0xb4, 0x51, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xb424, 0x3f51, 0xb424, 0x3f51, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f51b424, 0x3f51b424, 0x0, 0x0}, v2_int64 = {0x3f51b4243f51b424, 0x0}, uint128 = 0x3f51b4243f51b424}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6cd07b048` and is now `0x0`. `rcx` was `0xff` and is now `0x9544560`. `rdx` was `0x7ff6cd07b048` and is now `0x5ffe28`. `r8` was `0x9587990` and is now `0x9541fc0`. `r9` was `0x9587990` and is now `0x0`. `r10` was `0x960dfe0` and is now `0x4`. `r11` was `0x7ff6cd0763f0` and is now `0x5ff9e0`. `rip` was `0x7ff6cccf1590` and is now `0x7ff6cccf1595`. The instruction is 5 bytes long (`e8 69 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 92, line 143: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1595 <main.main_World+25>:    call   0x7ff6cccf38a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6cccf159a     <main.main_World+30>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x774b30           7818032              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x286800           2648064                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xce3, 0xab0f, 0x8f89, 0x3ffc, 0xce3, 0xab0f, 0x8f89, 0x3ffc}, v8_half = {0xce3, 0xab0f, 0x8f89, 0x3ffc, 0xce3, 0xab0f, 0x8f89, 0x3ffc}, v4_float = {0xab0f0ce3, 0x3ffc8f89, 0xab0f0ce3, 0x3ffc8f89}, v2_double = {0x3ffc8f89ab0f0ce3, 0x3ffc8f89ab0f0ce3}, v16_int8 = {0xe3, 0xc, 0xf, 0xab, 0x89, 0x8f, 0xfc, 0x3f, 0xe3, 0xc, 0xf, 0xab, 0x89, 0x8f, 0xfc, 0x3f}, v8_int16 = {0xce3, 0xab0f, 0x8f89, 0x3ffc, 0xce3, 0xab0f, 0x8f89, 0x3ffc}, v4_int32 = {0xab0f0ce3, 0x3ffc8f89, 0xab0f0ce3, 0x3ffc8f89}, v2_int64 = {0x3ffc8f89ab0f0ce3, 0x3ffc8f89ab0f0ce3}, uint128 = 0x3ffc8f89ab0f0ce33ffc8f89ab0f0ce3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x13c0, 0x298b, 0x70a2, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x13c0, 0x298b, 0x70a2, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x298b13c0, 0x3fc770a2, 0x0, 0x0}, v2_double = {0x3fc770a2298b13c0, 0x0}, v16_int8 = {0xc0, 0x13, 0x8b, 0x29, 0xa2, 0x70, 0xc7, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x13c0, 0x298b, 0x70a2, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x298b13c0, 0x3fc770a2, 0x0, 0x0}, v2_int64 = {0x3fc770a2298b13c0, 0x0}, uint128 = 0x3fc770a2298b13c0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9544560` and is now `0x774b30`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9541fc0` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x5ff9e0` and is now `0x286800`. `rip` was `0x7ff6cccf1595` and is now `0x7ff6cccf159a`. The instruction is 5 bytes long (`e8 0a 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 92, line 144: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6cccf159a <main.main_World+30>:    jmp    0x7ff6cccf14b5 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6cccf14b5     <main.main_Next>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x774b30           7818032                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x286800           2648064                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6cccf159a` and is now `0x7ff6cccf14b5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 92, line 100: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6cccf14b5 <main.main_Next>:    call   0x7ff6cccf3865 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6cccf14ba     <main.main_Next+5>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x774b30           7818032              * r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x286800           2648064                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x1` and is now `0x3`. `rip` was `0x7ff6cccf14b5` and is now `0x7ff6cccf14ba`. The instruction is 5 bytes long (`e8 ab 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 92, line 101: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ba <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6cccf14bc     <main.main_Next+7>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x774b30           7818032                r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x286800           2648064                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6cccf14ba` and is now `0x7ff6cccf14bc`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 92, line 102: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14bc <main.main_Next+7>:    je     0x7ff6cccf159f <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6cccf159f     <main.main_Close>
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x774b30           7818032                r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x286800           2648064                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6cccf14bc` and is now `0x7ff6cccf159f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 92, line 146: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6cccf159f <main.main_Close>:    call   0x7ff6cccf38b2 <Close_Screen>
(gdb) nexti
[Thread 1192.0x6784 exited with code 0]
[Thread 1192.0x5c18 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf15a4     <main.main_Pop_Regi…
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff6cce24aa3     140697976064675        cs     0x33               51
* rdx 0x7ff6cce24aa3     140697976064675      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x774b30` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6cce24aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x3` and is now `0x7ff6cce24aa3`. `r11` was `0x286800` and is now `0x246`. `rip` was `0x7ff6cccf159f` and is now `0x7ff6cccf15a4`. The instruction is 5 bytes long (`e8 0e 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 92, line 148: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6cccf15a4 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf15a6     <main.main_Pop_Regi…
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6cce24aa3     140697976064675        cs     0x33               51
  rdx 0x7ff6cce24aa3     140697976064675        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6cccf15a4` and is now `0x7ff6cccf15a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 92, line 149: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6cccf15a6 <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf15aa     <main.main_Pop_Regi…
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6cce24aa3     140697976064675        cs     0x33               51
  rdx 0x7ff6cce24aa3     140697976064675        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6cccf10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6cce081c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6cccf15a6` and is now `0x7ff6cccf15aa`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 69 of 92, line 150: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6cccf15aa <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf10c9     <__tmainCRTStartup+…
  rbx 0x7ff6cd083490     140697978549392        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6cce24aa3     140697976064675        cs     0x33               51
  rdx 0x7ff6cce24aa3     140697976064675        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x738de0           7572960                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x738970           7571824                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6cce081c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6cccf10c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6cccf15aa` and is now `0x7ff6cccf10c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 cf cc f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+126
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 70 of 92, line 106: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ce <main.main_Next+25>:    je     0x7ff6cccf14f4 <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14d0     <main.main_Next+27>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x788de0           7900640                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788970           7899504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6cccf14ce` and is now `0x7ff6cccf14d0`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 92, line 107: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14d0 <main.main_Next+27>:    movss  xmm0,DWORD PTR [rip+0x119b7c]        # 0x7ff6cce0b054 <Turn_Speed>
(gdb) x/4xb 0x7ff6cce0b054
0x7ff6cce0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14d8     <main.main_Next+35>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x788de0           7900640                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788970           7899504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cce0b054
0x7ff6cce0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cce0b054`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6cccf14d0` and is now `0x7ff6cccf14d8`. The instruction is 8 bytes long (`f3 0f 10 05 7c 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cce0b054` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 72 of 92, line 108: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14d8 <main.main_Next+35>:    mulss  xmm0,DWORD PTR [rip+0x317b30]        # 0x7ff6cd009010 <Step>
(gdb) x/4xb 0x7ff6cd009010
0x7ff6cd009010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14e0     <main.main_Next+43>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x788de0           7900640                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788970           7899504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd009010
0x7ff6cd009010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd009010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf14d8` and is now `0x7ff6cccf14e0`. The instruction is 8 bytes long (`f3 0f 59 05 30 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd009010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 73 of 92, line 109: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14e0 <main.main_Next+43>:    movss  xmm1,DWORD PTR [rip+0x324e10]        # 0x7ff6cd0162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14e8     <main.main_Next+51>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x788de0           7900640                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788970           7899504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6cccf14e0` and is now `0x7ff6cccf14e8`. The instruction is 8 bytes long (`f3 0f 10 0d 10 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd0162f8`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 74 of 92, line 110: `addss xmm1, xmm0`

*turn to the left*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14e8 <main.main_Next+51>:    addss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14ec     <main.main_Next+55>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x788de0           7900640                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788970           7899504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** It calculates with the lowest float of each register: 35 + 1.5 = 36.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf14e8` and is now `0x7ff6cccf14ec`. The instruction is 4 bytes long (`f3 0f 58 c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 92, line 111: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6cccf14ec <main.main_Next+55>:    movss  DWORD PTR [rip+0x324e04],xmm1        # 0x7ff6cd0162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf14f4     <main.main_Right>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x788de0           7900640                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x788970           7899504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x12    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 36.5.
- **Registers:**  `rip` was `0x7ff6cccf14ec` and is now `0x7ff6cccf14f4`. The instruction is 8 bytes long (`f3 0f 11 0d 04 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6cd0162f8` were `00 00 0c 42` and are now `00 00 12 42`. The lowest byte stands first. As a float that is 36.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+176
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 76 of 92, line 116: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1500 <main.main_Right+12>:    je     0x7ff6cccf1526 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1502     <main.main_Right+14>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x688de0           6852064                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688970           6850928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6cccf1500` and is now `0x7ff6cccf1502`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 92, line 117: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1502 <main.main_Right+14>:    movss  xmm0,DWORD PTR [rip+0x119b4a]        # 0x7ff6cce0b054 <Turn_Speed>
(gdb) x/4xb 0x7ff6cce0b054
0x7ff6cce0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf150a     <main.main_Right+22>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x688de0           6852064                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688970           6850928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cce0b054
0x7ff6cce0b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cce0b054`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6cccf1502` and is now `0x7ff6cccf150a`. The instruction is 8 bytes long (`f3 0f 10 05 4a 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cce0b054` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 78 of 92, line 118: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6cccf150a <main.main_Right+22>:    mulss  xmm0,DWORD PTR [rip+0x317afe]        # 0x7ff6cd009010 <Step>
(gdb) x/4xb 0x7ff6cd009010
0x7ff6cd009010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1512     <main.main_Right+30>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x688de0           6852064                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688970           6850928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd009010
0x7ff6cd009010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd009010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf150a` and is now `0x7ff6cccf1512`. The instruction is 8 bytes long (`f3 0f 59 05 fe 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd009010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 79 of 92, line 119: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1512 <main.main_Right+30>:    movss  xmm1,DWORD PTR [rip+0x324dde]        # 0x7ff6cd0162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf151a     <main.main_Right+38>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x688de0           6852064                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688970           6850928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6cccf1512` and is now `0x7ff6cccf151a`. The instruction is 8 bytes long (`f3 0f 10 0d de 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd0162f8`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 80 of 92, line 120: `subss xmm1, xmm0`

*turn to the right*

```text
(gdb) x/i $rip
=> 0x7ff6cccf151a <main.main_Right+38>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf151e     <main.main_Right+42>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x688de0           6852064                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688970           6850928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** It calculates with the lowest float of each register: 35 − 1.5 = 33.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf151a` and is now `0x7ff6cccf151e`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 92, line 121: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6cccf151e <main.main_Right+42>:    movss  DWORD PTR [rip+0x324dd2],xmm1        # 0x7ff6cd0162f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1526     <main.main_Fly>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x688de0           6852064                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x688970           6850928                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162f8
0x7ff6cd0162f8 <Eye_Angle>:    0x00    0x00    0x06    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 33.5.
- **Registers:**  `rip` was `0x7ff6cccf151e` and is now `0x7ff6cccf1526`. The instruction is 8 bytes long (`f3 0f 11 0d d2 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6cd0162f8` were `00 00 0c 42` and are now `00 00 06 42`. The lowest byte stands first. As a float that is 33.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+226
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 82 of 92, line 126: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1532 <main.main_Fly+12>:    je     0x7ff6cccf157c <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1534     <main.main_Fly+14>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6cccf1532` and is now `0x7ff6cccf1534`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 92, line 127: `movss xmm2, [Fly_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1534 <main.main_Fly+14>:    movss  xmm2,DWORD PTR [rip+0x119b1c]        # 0x7ff6cce0b058 <Fly_Speed>
(gdb) x/4xb 0x7ff6cce0b058
0x7ff6cce0b058 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf153c     <main.main_Fly+22>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cce0b058
0x7ff6cce0b058 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cce0b058`. That is the place that we call `Fly_Speed`. It copies one float, 4 bytes, from the memory at `[Fly_Speed]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6cccf1534` and is now `0x7ff6cccf153c`. The instruction is 8 bytes long (`f3 0f 10 15 1c 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cce0b058` (`Fly_Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 84 of 92, line 128: `mulss xmm2, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6cccf153c <main.main_Fly+22>:    mulss  xmm2,DWORD PTR [rip+0x317acc]        # 0x7ff6cd009010 <Step>
(gdb) x/4xb 0x7ff6cd009010
0x7ff6cd009010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1544     <main.main_Fly+30>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd009010
0x7ff6cd009010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd009010`. It calculates with the lowest float of each register: 200 × 0.01666667 = 3.333333. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf153c` and is now `0x7ff6cccf1544`. The instruction is 8 bytes long (`f3 0f 59 15 cc 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd009010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 85 of 92, line 129: `movss xmm0, [To_Front]`

*X of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1544 <main.main_Fly+30>:    movss  xmm0,DWORD PTR [rip+0x324dcc]        # 0x7ff6cd016318 <To_Front>
(gdb) x/4xb 0x7ff6cd016318
0x7ff6cd016318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf154c     <main.main_Fly+38>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd016318
0x7ff6cd016318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd016318`. It copies one float, 4 bytes, from the memory at `[To_Front]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6cccf1544` and is now `0x7ff6cccf154c`. The instruction is 8 bytes long (`f3 0f 10 05 cc 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd016318`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 86 of 92, line 130: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff6cccf154c <main.main_Fly+38>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1550     <main.main_Fly+42>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf154c` and is now `0x7ff6cccf1550`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 92, line 131: `addss xmm0, [Eye]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1550 <main.main_Fly+42>:    addss  xmm0,DWORD PTR [rip+0x324d94]        # 0x7ff6cd0162ec <Eye>
(gdb) x/4xb 0x7ff6cd0162ec
0x7ff6cd0162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1558     <main.main_Fly+50>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162ec
0x7ff6cd0162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162ec`. It calculates with the lowest float of each register: 0 + 600 = 600. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf1550` and is now `0x7ff6cccf1558`. The instruction is 8 bytes long (`f3 0f 58 05 94 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd0162ec`: `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 88 of 92, line 132: `movss [Eye], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1558 <main.main_Fly+50>:    movss  DWORD PTR [rip+0x324d8c],xmm0        # 0x7ff6cd0162ec <Eye>
(gdb) x/4xb 0x7ff6cd0162ec
0x7ff6cd0162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1560     <main.main_Fly+58>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162ec
0x7ff6cd0162ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162ec`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is 600.
- **Registers:**  `rip` was `0x7ff6cccf1558` and is now `0x7ff6cccf1560`. The instruction is 8 bytes long (`f3 0f 11 05 8c 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6cd0162ec`: `00 00 16 44`. The same bytes stood there before, so nothing looks different.

#### Step 89 of 92, line 133: `movss xmm0, [To_Front+4]`

*Y of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1560 <main.main_Fly+58>:    movss  xmm0,DWORD PTR [rip+0x324db4]        # 0x7ff6cd01631c <To_Front+4>
(gdb) x/4xb 0x7ff6cd01631c
0x7ff6cd01631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1568     <main.main_Fly+66>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd01631c
0x7ff6cd01631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd01631c`. It copies one float, 4 bytes, from the memory at `[To_Front+4]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6cccf1560` and is now `0x7ff6cccf1568`. The instruction is 8 bytes long (`f3 0f 10 05 b4 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd01631c`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 90 of 92, line 134: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1568 <main.main_Fly+66>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf156c     <main.main_Fly+70>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf1568` and is now `0x7ff6cccf156c`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 92, line 135: `addss xmm0, [Eye+4]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff6cccf156c <main.main_Fly+70>:    addss  xmm0,DWORD PTR [rip+0x324d7c]        # 0x7ff6cd0162f0 <Eye+4>
(gdb) x/4xb 0x7ff6cd0162f0
0x7ff6cd0162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf1574     <main.main_Fly+78>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162f0
0x7ff6cd0162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162f0`. It calculates with the lowest float of each register: 0 + 60 = 60. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6cccf156c` and is now `0x7ff6cccf1574`. The instruction is 8 bytes long (`f3 0f 58 05 7c 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6cd0162f0`: `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 92 of 92, line 136: `movss [Eye+4], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6cccf1574 <main.main_Fly+78>:    movss  DWORD PTR [rip+0x324d74],xmm0        # 0x7ff6cd0162f0 <Eye+4>
(gdb) x/4xb 0x7ff6cd0162f0
0x7ff6cd0162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6cccf157c     <main.main_World>
  rbx 0x7ff6cd083490     140697978549392        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6cce0b084     140697975959684        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8de0           8031712                es     0x2b               43
  rbp 0x7ff6cd083498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7a8970           8030576                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6cd083490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6cd083490
0x5ffe80:    0x0000000000000001    0x00007ff6cccf10c9
(gdb) x/4xb 0x7ff6cd0162f0
0x7ff6cd0162f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6cd0162f0`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is 60.
- **Registers:**  `rip` was `0x7ff6cccf1574` and is now `0x7ff6cccf157c`. The instruction is 8 bytes long (`f3 0f 11 05 74 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6cd0162f0`: `00 00 70 42`. The same bytes stood there before, so nothing looks different.

**This page shows the steps 63 to 112 of the 112 steps of `where`.** You find all of them in the extra book [58-floors.pdf](../textbook/steps/58-floors.pdf).

---

## More Programs

The extra book [58-floors.pdf](../textbook/steps/58-floors.pdf) shows the steps of the other programs of this chapter, too: `broken` (92), `dance` (113), `fixed` (92), `flood` (105).

[Back to Week 84](WEEK084.md)
