# Week 70a: Every Line and Every Step in GDB

This is the second notebook of [Week 70](WEEK070.md), *Project: A 2D Game, Chips, Guards and the End*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 69a](../WEEK069/WEEK069a.md) has stopped. There you also find the source code of `clock`, and the way into `gdb`.

#### Step 129 of 648, line 678: `dec ecx`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1925 <Write_Score.Write_Score_Next+12>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1927     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x4                4                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** `ecx` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `rcx` was `0x5` and is now `0x4`. `rip` was `0x7ff7b40e1925` and is now `0x7ff7b40e1927`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 648, line 679: `jns .Write_Score_Next`

*repeat until place 0 is written*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1927 <Write_Score.Write_Score_Next+14>:    jns    0x7ff7b40e1919 <Write_Score.Write_Score_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1919     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x4                4                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Write_Score_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1927` and is now `0x7ff7b40e1919`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 648, line 674: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1919 <Write_Score.Write_Score_Next>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e191b     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x4                4                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
* rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 48 (in hex `0x30`).
- **Registers:**  `rdx` was `0x30` and is now `0x0`. `rip` was `0x7ff7b40e1919` and is now `0x7ff7b40e191b`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 648, line 675: `div r11d`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff7b40e191b <Write_Score.Write_Score_Next+2>:    div    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e191e     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x4                4                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x0                0                      r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 0. It is divided by `r11d`, which is 10. Division gives two results: 0 : 10 = 0, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rip` was `0x7ff7b40e191b` and is now `0x7ff7b40e191e`. The instruction is 3 bytes long (`41 f7 f3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 648, line 676: `add edx, '0'`

*make it a letter*

```text
(gdb) x/i $rip
=> 0x7ff7b40e191e <Write_Score.Write_Score_Next+5>:    add    edx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1921     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
* rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** `edx` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x30`. `rip` was `0x7ff7b40e191e` and is now `0x7ff7b40e1921`. The instruction is 3 bytes long (`83 c2 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 648, line 677: `mov [r10+rcx], dl`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1921 <Write_Score.Write_Score_Next+8>:    mov    BYTE PTR [r10+rcx*1],dl
(gdb) x/1xb 0x7ff7b41c3110
0x7ff7b41c3110 <Digits+4>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1925     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x4                4                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
(gdb) x/1xb 0x7ff7b41c3110
0x7ff7b41c3110 <Digits+4>:    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x7ff7b41c310c` and `rcx` holds `4`. It calculates `r10+rcx` and gets `0x7ff7b41c3110`. It copies 1 byte from `dl` into the memory at `[r10+rcx]`. The number is 48 (in hex `0x30`). Before, the memory at `[r10+rcx]` held `0`. That old number is gone now. `dl` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7b40e1921` and is now `0x7ff7b40e1925`. The instruction is 4 bytes long (`41 88 14 0a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7b41c3110` were `00` and are now `30`. The lowest byte stands first.

#### Step 135 of 648, line 678: `dec ecx`

*go one place back*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1925 <Write_Score.Write_Score_Next+12>:    dec    ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1927     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x3                3                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** `ecx` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `rcx` was `0x4` and is now `0x3`. `rip` was `0x7ff7b40e1925` and is now `0x7ff7b40e1927`. The instruction is 2 bytes long (`ff c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 648, line 679: `jns .Write_Score_Next`

*repeat until place 0 is written*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1927 <Write_Score.Write_Score_Next+14>:    jns    0x7ff7b40e1919 <Write_Score.Write_Score_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e1919     <Write_Score.Write_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdb8           0x5ffdb8               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdb8:    0x00007ff7b40e19d3    0x000000000407d710
0x5ffdc8:    0x00007ff7b40e185c    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x00000000094ece48    0x00007ff7b41c3130
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Write_Score_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7b40e1927` and is now `0x7ff7b40e1919`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-315
(gdb) continue
```

#### Step 137 of 648, line 680: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1929 <Write_Score.Write_Score_Next+16>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19d3     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x296              [ PF AF SF IF ]
  rcx 0xffffffff         4294967295             r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7b40e19d3`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdb8` and is now `0x5ffdc0`. `rip` was `0x7ff7b40e1929` and is now `0x7ff7b40e19d3`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdb8`. There stood `d3 19 0e b4 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 138 of 648, line 746: `lea rcx, [Digits]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19d3 <Draw_Top.Draw_Top_Push_Registers+23>:    lea    rcx,[rip+0xe1732]        # 0x7ff7b41c310c <Digits>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19da     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x296              [ PF AF SF IF ]
* rcx 0x7ff7b41c310c     140701855396108        r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x30               48                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7b41c310c` goes into `rcx`.
- **Registers:**  `rcx` was `0xffffffff` and is now `0x7ff7b41c310c`. `rip` was `0x7ff7b40e19d3` and is now `0x7ff7b40e19da`. The instruction is 7 bytes long (`48 8d 0d 32 17 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 648, line 747: `mov edx, 16`

*column*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19da <Draw_Top.Draw_Top_Push_Registers+30>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7b40e19df     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x296              [ PF AF SF IF ]
  rcx 0x7ff7b41c310c     140701855396108        r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
* rdx 0x10               16                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held 48 (in hex `0x30`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x30` and is now `0x10`. `rip` was `0x7ff7b40e19da` and is now `0x7ff7b40e19df`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 648, line 748: `mov r8d, 16`

*row*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19df <Draw_Top.Draw_Top_Push_Registers+35>:    mov    r8d,0x10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x10               16                   * rip    0x7ff7b40e19e5     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x10000            65536                  eflags 0x296              [ PF AF SF IF ]
  rcx 0x7ff7b41c310c     140701855396108        r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x10               16                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** It puts the number 16 (in hex `0x10`) into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x10`. `rip` was `0x7ff7b40e19df` and is now `0x7ff7b40e19e5`. The instruction is 6 bytes long (`41 b8 10 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 648, line 749: `mov r9d, 20`

*size of the letters*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19e5 <Draw_Top.Draw_Top_Push_Registers+41>:    mov    r9d,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x10               16                   * rip    0x7ff7b40e19eb     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144      * r9  0x14               20                     eflags 0x296              [ PF AF SF IF ]
  rcx 0x7ff7b41c310c     140701855396108        r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x10               16                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** It puts the number 20 (in hex `0x14`) into `r9d`. That fills 4 bytes. Before, `r9d` held 65536 (in hex `0x10000`). That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x10000` and is now `0x14`. `rip` was `0x7ff7b40e19e5` and is now `0x7ff7b40e19eb`. The instruction is 6 bytes long (`41 b9 14 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 648, line 750: `mov dword [rsp+32], GOLD`

*color*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19eb <Draw_Top.Draw_Top_Push_Registers+47>:    mov    DWORD PTR [rsp+0x20],0xff32befa
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x10               16                   * rip    0x7ff7b40e19f3     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x14               20                     eflags 0x296              [ PF AF SF IF ]
  rcx 0x7ff7b41c310c     140701855396108        r10 0x7ff7b41c310c     140701855396108        cs     0x33               51
  rdx 0x10               16                     r11 0xa                10                     ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0xfa    0xbe    0x32    0xff
```

- **What:** First the processor works out the address. `rsp` holds 6290880 (in hex `0x5ffdc0`). It calculates `rsp+0x20` and gets `0x5ffde0`. It puts the number `0xff32befa` into the memory at `[rsp+32]`. That fills 4 bytes. Before, the memory at `[rsp+32]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff7b40e19eb` and is now `0x7ff7b40e19f3`. The instruction is 8 bytes long (`c7 44 24 20 fa be 32 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffde0` were `00 00 00 00` and are now `fa be 32 ff`. The lowest byte stands first. As a number that is `0xff32befa` (with a sign that is -13451526).

#### Step 143 of 648, line 751: `call DrawText`

*draw the text*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19f3 <Draw_Top.Draw_Top_Push_Registers+55>:    call   0x7ff7b413b4d0 <DrawText>
(gdb) nexti
(gdb) info registers
* rax 0x100              256                  * r8  0x958b790          156809104            * rip    0x7ff7b40e19f8     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144      * r9  0x958b790          156809104            * eflags 0x206              [ PF IF ]
* rcx 0xa9baa90          177973904            * r10 0x9611fe0          157360096              cs     0x33               51
* rdx 0x0                0                    * r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42900000, 0x0, 0x0, 0x0}, v2_double = {0x42900000, 0x0}, v16_int8 = {0x0, 0x0, 0x90, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4290, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42900000, 0x0, 0x0, 0x0}, v2_int64 = {0x42900000, 0x0}, uint128 = 0x42900000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41800000, 0x0, 0x0, 0x0}, v2_double = {0x41800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4180, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41800000, 0x0, 0x0, 0x0}, v2_int64 = {0x41800000, 0x0}, uint128 = 0x41800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_double = {0xbf7fef9d, 0x0}, v16_int8 = {0x9d, 0xef, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xef9d, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7fef9d, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7fef9d, 0x0}, uint128 = 0xbf7fef9d}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2c0000, 0x0, 0x0, 0x0}, v2_double = {0x3f2c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x2c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f2c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2c0000, 0x0}, uint128 = 0x3f2c0000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3db00000, 0x0, 0x0, 0x0}, v2_double = {0x3db00000, 0x0}, v16_int8 = {0x0, 0x0, 0xb0, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3db0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3db00000, 0x0, 0x0, 0x0}, v2_int64 = {0x3db00000, 0x0}, uint128 = 0x3db00000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41200000, 0x0, 0x0, 0x0}, v2_double = {0x41200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4120, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41200000, 0x0, 0x0, 0x0}, v2_int64 = {0x41200000, 0x0}, uint128 = 0x41200000}
```

- **What:** It calls a function that we did not write: `DrawText`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x100`. `rcx` was `0x7ff7b41c310c` and is now `0xa9baa90`. `rdx` was `0x10` and is now `0x0`. `r8` was `0x10` and is now `0x958b790`. `r9` was `0x14` and is now `0x958b790`. `r10` was `0x7ff7b41c310c` and is now `0x9611fe0`. `r11` was `0xa` and is now `0x41200000`. `rip` was `0x7ff7b40e19f3` and is now `0x7ff7b40e19f8`. The instruction is 5 bytes long (`e8 d8 9a 05 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 144 of 648, line 752: `movss xmm0, [Rest]`

*load the time that is left*

```text
(gdb) x/i $rip
=> 0x7ff7b40e19f8 <Draw_Top.Draw_Top_Push_Registers+60>:    movss  xmm0,DWORD PTR [rip+0xe17c8]        # 0x7ff7b41c31c8 <Rest>
(gdb) x/4xb 0x7ff7b41c31c8
0x7ff7b41c31c8 <Rest>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x100              256                    r8  0x958b790          156809104            * rip    0x7ff7b40e1a00     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x958b790          156809104              eflags 0x206              [ PF IF ]
  rcx 0xa9baa90          177973904              r10 0x9611fe0          157360096              cs     0x33               51
  rdx 0x0                0                      r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
(gdb) x/4xb 0x7ff7b41c31c8
0x7ff7b41c31c8 <Rest>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b41c31c8`. It copies one float, 4 bytes, from the memory at `[Rest]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff7b40e19f8` and is now `0x7ff7b40e1a00`. The instruction is 8 bytes long (`f3 0f 10 05 c8 17 0e 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b41c31c8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 145 of 648, line 753: `mulss xmm0, [Pixels]`

*make pixels out of it*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a00 <Draw_Top.Draw_Top_Push_Registers+68>:    mulss  xmm0,DWORD PTR [rip+0xa077b]        # 0x7ff7b4182183 <Pixels>
(gdb) x/4xb 0x7ff7b4182183
0x7ff7b4182183 <Pixels>:    0x00    0x00    0x20    0x41
(gdb) stepi
(gdb) info registers
  rax 0x100              256                    r8  0x958b790          156809104            * rip    0x7ff7b40e1a08     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x958b790          156809104              eflags 0x206              [ PF IF ]
  rcx 0xa9baa90          177973904              r10 0x9611fe0          157360096              cs     0x33               51
  rdx 0x0                0                      r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
(gdb) x/4xb 0x7ff7b4182183
0x7ff7b4182183 <Pixels>:    0x00    0x00    0x20    0x41
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff7b4182183`. That is the place that we call `Pixels`. It calculates with the lowest float of each register: 0 × 10 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff7b40e1a00` and is now `0x7ff7b40e1a08`. The instruction is 8 bytes long (`f3 0f 59 05 7b 07 0a 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7b4182183` (`Pixels`): `00 00 20 41`. The lowest byte stands first. Reading does not change them. As a float that is 10.

#### Step 146 of 648, line 754: `cvttss2si r8d, xmm0`

*the width of the bar*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a08 <Draw_Top.Draw_Top_Push_Registers+76>:    cvttss2si r8d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x100              256                  * r8  0x0                0                    * rip    0x7ff7b40e1a0d     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x958b790          156809104              eflags 0x206              [ PF IF ]
  rcx 0xa9baa90          177973904              r10 0x9611fe0          157360096              cs     0x33               51
  rdx 0x0                0                      r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a whole number from the float 0. Everything behind the point is cut off, and `r8d` becomes 0.
- **Registers:**  `r8` was `0x958b790` and is now `0x0`. `rip` was `0x7ff7b40e1a08` and is now `0x7ff7b40e1a0d`. The instruction is 5 bytes long (`f3 44 0f 2c c0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 648, line 755: `mov ecx, 20`

*load the left edge*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a0d <Draw_Top.Draw_Top_Push_Registers+81>:    mov    ecx,0x14
(gdb) stepi
(gdb) info registers
  rax 0x100              256                    r8  0x0                0                    * rip    0x7ff7b40e1a12     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x958b790          156809104              eflags 0x206              [ PF IF ]
* rcx 0x14               20                     r10 0x9611fe0          157360096              cs     0x33               51
  rdx 0x0                0                      r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** It puts the number 20 (in hex `0x14`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xa9baa90`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0xa9baa90` and is now `0x14`. `rip` was `0x7ff7b40e1a0d` and is now `0x7ff7b40e1a12`. The instruction is 5 bytes long (`b9 14 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 648, line 756: `mov edx, 42`

*load the top edge*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a12 <Draw_Top.Draw_Top_Push_Registers+86>:    mov    edx,0x2a
(gdb) stepi
(gdb) info registers
  rax 0x100              256                    r8  0x0                0                    * rip    0x7ff7b40e1a17     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x958b790          156809104              eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x9611fe0          157360096              cs     0x33               51
* rdx 0x2a               42                     r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** It puts the number 42 (in hex `0x2a`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2a`. `rip` was `0x7ff7b40e1a12` and is now `0x7ff7b40e1a17`. The instruction is 5 bytes long (`ba 2a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 648, line 757: `mov r9d, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a17 <Draw_Top.Draw_Top_Push_Registers+91>:    mov    r9d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x100              256                    r8  0x0                0                    * rip    0x7ff7b40e1a1d     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144      * r9  0x4                4                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x9611fe0          157360096              cs     0x33               51
  rdx 0x2a               42                     r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
```

- **What:** It puts the number `4` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x958b790`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x958b790` and is now `0x4`. `rip` was `0x7ff7b40e1a17` and is now `0x7ff7b40e1a1d`. The instruction is 6 bytes long (`41 b9 04 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 648, line 758: `mov dword [rsp+32], GOLD`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff7b40e1a1d <Draw_Top.Draw_Top_Push_Registers+97>:    mov    DWORD PTR [rsp+0x20],0xff32befa
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0xfa    0xbe    0x32    0xff
(gdb) stepi
(gdb) info registers
  rax 0x100              256                    r8  0x0                0                    * rip    0x7ff7b40e1a25     <Draw_Top.Draw_Top_…
  rbx 0x7ff7b41c3130     140701855396144        r9  0x4                4                      eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x9611fe0          157360096              cs     0x33               51
  rdx 0x2a               42                     r11 0x41200000         1092616192             ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x699c40           6921280                es     0x2b               43
  rbp 0x7ff7b41ceab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdc0           0x5ffdc0               r15 0x6997d0           6920144                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc0:    0x000000000407d710    0x00007ff7b40e185c
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x00000000ff32befa    0x00000000094ece48
0x5ffdf0:    0x00007ff7b41c3130    0x00007ff7b40e197f
(gdb) x/4xb 0x5ffde0
0x5ffde0:    0xfa    0xbe    0x32    0xff
```

- **What:** First the processor works out the address. `rsp` holds 6290880 (in hex `0x5ffdc0`). It calculates `rsp+0x20` and gets `0x5ffde0`. It puts the number `0xff32befa` into the memory at `[rsp+32]`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen.
- **Registers:**  `rip` was `0x7ff7b40e1a1d` and is now `0x7ff7b40e1a25`. The instruction is 8 bytes long (`c7 44 24 20 fa be 32 ff`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5ffde0`: `fa be 32 ff`. The same bytes stood there before, so nothing looks different.

---

## `game.asm`: the source code

```nasm
;
; FILE: game.asm
;
; DESCRIPTION:
; Data Run: get all the chips and leave.
; Letters make the map. The player collects the chips, avoids the
; guards and leaves through the exit.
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
extern DrawText                                                 ; draws text
extern EndDrawing                                               ; shows the finished picture
extern GetFrameTime                                             ; gives the time of one picture
extern InitWindow                                               ; opens a window
extern IsKeyDown                                                ; asks if a key is held down
extern IsKeyPressed                                             ; asks if a key was just pressed
extern SetTargetFPS                                             ; sets the pictures per second
extern WindowShouldClose                                        ; asks if the window should close

global main                                                     ; let the linker see main

WIDTH                         equ 640                           ; width of the window
HEIGHT                        equ 400                           ; height of the window
NIGHT                         equ 0xFF0E0C08                    ; nearly black
GREEN                         equ 0xFF88FF39                    ; bright green
RED                           equ 0xFF3C28E6                    ; warning red
GOLD                          equ 0xFF32BEFA                    ; warm yellow
WHITE                         equ 0xFFEEF0EB                    ; nearly white
GRAY                          equ 0xFF5A5446                    ; dark gray
DARK                          equ 0xFF2D2A23                    ; nearly invisible
LEFT                          equ 263                           ; number of the key
RIGHT                         equ 262                           ; number of the key
UP                            equ 265                           ; number of the key
DOWN                          equ 264                           ; number of the key
SPACE                         equ 32                            ; number of the key
TILE                          equ 32                            ; pixels of one tile
COLUMNS                       equ 20                            ; tiles in one row
ROWS                          equ 11                            ; rows of the map
TOP                           equ 48                            ; pixels above the map
SIZE                          equ 22                            ; pixels of player and guards
MARGIN                        equ 5                             ; free pixels around them in a tile

TITLE                         equ 0                             ; the game waits for the start
PLAY                          equ 1                             ; the game runs
WON                           equ 2                             ; the player has won
LOST                          equ 3                             ; the player has lost
MOST                          equ 8                             ; places for guards

struc Look                                                      ; how a letter of the map looks
.letter:
  resd      1                                                   ; the letter
.gap:
  resd      1                                                   ; free pixels at each side
.color:
  resd      1                                                   ; color
endstruc

struc Guard                                                     ; one guard
.place:
  resd      2                                                   ; column and row
.axis:
  resd      1                                                   ; 0 to the side, 1 up and down
.way:
  resd      1                                                   ; 1.0 forward, -1.0 back
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Data Run", 0                                       ; title of the window
Level:
  db        "####################"                              ; row 0
  db        "#P..#....o...#....o#"                              ; row 1
  db        "#.#.#.####.#.#.##.##"                              ; row 2
  db        "#.#...#o...#...#...#"                              ; row 3
  db        "#.#####.##.#####.#.#"                              ; row 4
  db        "#...h.........h..#o#"                              ; row 5
  db        "#.###.####.###.##..#"                              ; row 6
  db        "#o#...#...v#...#...#"                              ; row 7
  db        "###.#.#.##.#.#.#.#.#"                              ; row 8
  db        "#...#o..#o...#...#E#"                              ; row 9
  db        "####################"                              ; row 10
Looks:
  dd        '#', 1, GRAY                                        ; wall
  dd        'o', 12, GOLD                                       ; chip with data
  dd        'E', 4, DARK                                        ; exit, closed
  dd        'O', 4, WHITE                                       ; exit, open
Looks_End:
Messages:
  dq        Text_Title, 0, Text_Won, Text_Lost                  ; one text per state
Text_Title:
  db        "DATA RUN - PRESS SPACE", 0                         ; before the game
Text_Won:
  db        "YOU GOT IT ALL", 0                                 ; after a win
Text_Lost:
  db        "THEY CAUGHT YOU", 0                                ; after the last life
Speed:
  dd        120.0                                               ; the player, pixels per second
Time_Most:
  dd        0.05                                                ; longest time of one picture
Guard_Speed:
  dd        90.0                                                ; the guards, pixels per second
Touch:
  dd        400.0                                               ; 20 pixels, as a square
State:
  dd        TITLE                                               ; what the game is doing

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Map:
  resb      COLUMNS*ROWS                                        ; the level while it is played
Digits:
  resb      8                                                   ; text of the points, and the 0
  alignb    8                                                   ; begin at a multiple of 8
Exit:
  resq      1                                                   ; address of the exit in the map
Player:
  resd      2                                                   ; column and row
Start:
  resd      2                                                   ; where the player begins
Guards:
  resb      MOST*Guard_size                                     ; all guards
Guard_Count:
  resd      1                                                   ; how many guards there are
Score:
  resd      1                                                   ; the points
Lives:
  resd      1                                                   ; how many lives are left
Chips:
  resd      1                                                   ; how many chips are left
Time:
  resd      1                                                   ; seconds since the last picture
Step:
  resd      1                                                   ; the way that somebody tries to go

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Begins a new game.
;
; @details The level is copied, so the original stays as it is.
;
; @param   None
; @retval  None
;
Start_Game:
.Start_Game_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       dword [Score], 0                                    ; no points yet
  mov       dword [Lives], 3                                    ; three lives
  mov       dword [Chips], 0                                    ; they are counted now
  mov       dword [Guard_Count], 0                              ; no guard yet
  mov       dword [State], PLAY                                 ; the game runs
  xor       ebx, ebx                                            ; begin with letter 0
.Start_Game_Next:
  lea       r10, [Level]                                        ; load address of the level
  mov       ecx, ebx                                            ; load the number of the tile
  movzx     edx, byte [r10+rbx]                                 ; load the letter
  call      Put_Letter                                          ; put it into the map
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COLUMNS*ROWS                                   ; compare with the count
  jl        .Start_Game_Next                                    ; repeat for all
.Start_Game_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts one letter of the level into the map.
;
; @details The player and the guards become things that can move.
;
; @param   ecx  number of the tile
; @param   edx  the letter
; @retval  None
;
Put_Letter:
.Put_Letter_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       r10d, ecx                                           ; keep the number
  mov       r11d, edx                                           ; keep the letter
  lea       rbx, [Map]                                          ; load address of the map
  add       rbx, r10                                            ; address of the tile
  mov       byte [rbx], '.'                                     ; expect an empty tile
  mov       eax, r10d                                           ; load the number
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, COLUMNS                                        ; load the tiles of a row
  div       ecx                                                 ; eax is the row, edx the column
  imul      edx, edx, TILE                                      ; column in pixels
  add       edx, MARGIN                                         ; in the middle of the tile
  cvtsi2ss  xmm0, edx                                           ; make it a float
  imul      eax, eax, TILE                                      ; row in pixels
  add       eax, MARGIN                                         ; in the middle of the tile
  cvtsi2ss  xmm1, eax                                           ; make it a float
  cmp       r11d, 'P'                                           ; is it the player?
  je        .Put_Letter_Player                                  ; yes, go there
  cmp       r11d, 'h'                                           ; a guard that walks to the side?
  je        .Put_Letter_Guard                                   ; yes, go there
  cmp       r11d, 'v'                                           ; a guard that walks up and down?
  je        .Put_Letter_Guard                                   ; yes, go there
  mov       [rbx], r11b                                         ; no, keep the letter
  cmp       r11d, 'E'                                           ; is it the exit?
  jne       .Put_Letter_Chip                                    ; no, ask the next question
  mov       [Exit], rbx                                         ; keep its address
.Put_Letter_Chip:
  cmp       r11d, 'o'                                           ; is it a chip?
  jne       .Put_Letter_Pop_Registers                           ; no, done
  inc       dword [Chips]                                       ; one more to collect
  jmp       .Put_Letter_Pop_Registers                           ; done
.Put_Letter_Player:
  movss     [Player], xmm0                                      ; the player stands here
  movss     [Player+4], xmm1                                    ; keep the row, too
  mov       rax, [Player]                                       ; load both numbers at once
  mov       [Start], rax                                        ; keep the place for later
  jmp       .Put_Letter_Pop_Registers                           ; done
.Put_Letter_Guard:
  mov       eax, [Guard_Count]                                  ; load the number of guards
  inc       dword [Guard_Count]                                 ; one more
  imul      eax, eax, Guard_size                                ; the distance in the list
  lea       rbx, [Guards]                                       ; load address of the list
  add       rbx, rax                                            ; address of the new guard
  movss     [rbx+Guard.place], xmm0                             ; store the column
  movss     [rbx+Guard.place+4], xmm1                           ; store the row
  xor       eax, eax                                            ; expect axis 0
  cmp       r11d, 'v'                                           ; does it walk up and down?
  sete      al                                                  ; then it is axis 1
  mov       [rbx+Guard.axis], eax                               ; store the axis
  mov       dword [rbx+Guard.way], __?float32?__(1.0)           ; forward
.Put_Letter_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Turns two keys into a direction.
;
; @details If both are held, they cancel each other.
;
; @param   ecx  key for back
; @param   edx  key for forward
; @retval  xmm0  -1, 0 or 1
;
Read_Axis:
.Read_Axis_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ebx, edx                                            ; keep the second key
  call      IsKeyDown                                           ; is the first key down?
  movzx     r12d, al                                            ; keep the answer, 0 or 1
  mov       ecx, ebx                                            ; load the second key
  call      IsKeyDown                                           ; is it down?
  movzx     eax, al                                             ; make it a dword
  sub       eax, r12d                                           ; forward minus back
  cvtsi2ss  xmm0, eax                                           ; make it a float
.Read_Axis_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Finds the letter at a place of the map.
;
; @details Dividing by 32 is a shift by 5 bits.
;
; @param   ecx  column in pixels
; @param   edx  row in pixels
; @retval  rax  address of the letter
;
Find_Tile:
.Find_Tile_Calculate:
  shr       ecx, 5                                              ; column in tiles
  shr       edx, 5                                              ; row in tiles
  imul      edx, edx, COLUMNS                                   ; tiles in all rows above
  add       edx, ecx                                            ; add the column
  lea       rax, [Map]                                          ; load address of the map
  add       rax, rdx                                            ; address of the letter
  ret                                                           ; return to caller

;
; @brief   Asks if a player or a guard can stand at a place.
;
; @details No corner of the box may be in a wall.
;
; @param   rcx  address of the place
; @retval  eax  1 if it is free
;
Is_Free:
.Is_Free_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  xor       r12d, r12d                                          ; begin with corner 0
.Is_Free_Next:
  cvttss2si ecx, [rbx]                                          ; load the column
  cvttss2si edx, [rbx+4]                                        ; load the row
  test      r12d, 1                                             ; is it a corner on the right?
  jz        .Is_Free_Row                                        ; no, go on
  add       ecx, SIZE-1                                         ; yes, go to the right edge
.Is_Free_Row:
  test      r12d, 2                                             ; is it a lower corner?
  jz        .Is_Free_Look                                       ; no, go on
  add       edx, SIZE-1                                         ; yes, go to the lower edge
.Is_Free_Look:
  call      Find_Tile                                           ; which letter is there?
  cmp       byte [rax], '#'                                     ; is it a wall?
  je        .Is_Free_Wall                                       ; yes, the place is not free
  inc       r12d                                                ; go to the next corner
  cmp       r12d, 4                                             ; compare with the count
  jl        .Is_Free_Next                                       ; repeat for all corners
  mov       eax, 1                                              ; all corners are free
  jmp       .Is_Free_Pop_Registers                              ; done
.Is_Free_Wall:
  xor       eax, eax                                            ; the answer is no
.Is_Free_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves along one axis, if there is room.
;
; @details If not, the old place comes back.
;
; @param   rcx  address of the place
; @param   edx  axis, 0 or 1
; @retval  eax  1 if it moved
;
Try_Move:
.Try_Move_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [rcx+rdx*4]                                    ; address of this part of the place
  mov       r12d, [rbx]                                         ; keep the old number
  movss     xmm0, [Step]                                        ; load the step
  addss     xmm0, [rbx]                                         ; add it
  movss     [rbx], xmm0                                         ; try the new place
  call      Is_Free                                             ; is there room?
  cmp       eax, 0                                              ; is the answer no?
  jne       .Try_Move_Pop_Registers                             ; there is room, stay here
  mov       [rbx], r12d                                         ; go back
.Try_Move_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Moves the player with the arrow keys.
;
; @details Each axis is tried alone, so one can slide along a wall.
;
; @param   None
; @retval  None
;
Move_Player:
.Move_Player_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  mov       ecx, LEFT                                           ; load the first key
  mov       edx, RIGHT                                          ; load the second key
  call      Read_Axis                                           ; which direction?
  mulss     xmm0, [Speed]                                       ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  lea       rcx, [Player]                                       ; load address of the place
  mov       edx, 0                                              ; axis 0, to the side
  call      Try_Move                                            ; move, if there is room
  mov       ecx, UP                                             ; load the first key
  mov       edx, DOWN                                           ; load the second key
  call      Read_Axis                                           ; which direction?
  mulss     xmm0, [Speed]                                       ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  lea       rcx, [Player]                                       ; load address of the place
  mov       edx, 1                                              ; axis 1, up and down
  call      Try_Move                                            ; move, if there is room
.Move_Player_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Reads the time of this picture.
;
; @details After a long break the steps would be too large.
;
; @param   None
; @retval  None
;
Read_Time:
.Read_Time_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  call      GetFrameTime                                        ; seconds since the last picture
  minss     xmm0, [Time_Most]                                   ; never more than this
  movss     [Time], xmm0                                        ; keep it for all steps
.Read_Time_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Looks at the tile below the player.
;
; @details A chip is taken, an open exit ends the game.
;
; @param   None
; @retval  None
;
Take_Things:
.Take_Things_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cvttss2si ecx, [Player]                                       ; load the column
  add       ecx, SIZE/2                                         ; go to the center
  cvttss2si edx, [Player+4]                                     ; load the row
  add       edx, SIZE/2                                         ; go to the center
  call      Find_Tile                                           ; which letter is there?
  cmp       byte [rax], 'o'                                     ; is it a chip?
  je        .Take_Things_Chip                                   ; yes, take it
  cmp       byte [rax], 'O'                                     ; is it the open exit?
  jne       .Take_Things_Pop_Registers                          ; no, nothing to do
  mov       dword [State], WON                                  ; the player has won
  jmp       .Take_Things_Pop_Registers                          ; done
.Take_Things_Chip:
  mov       byte [rax], '.'                                     ; the tile is empty now
  add       dword [Score], 10                                   ; ten points
  dec       dword [Chips]                                       ; one chip less
  jnz       .Take_Things_Pop_Registers                          ; there are more
  mov       rax, [Exit]                                         ; load address of the exit
  mov       byte [rax], 'O'                                     ; open it
.Take_Things_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Moves all guards.
;
; @details At a wall a guard turns around.
;
; @param   None
; @retval  None
;
Move_Guards:
.Move_Guards_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rbx, [Guards]                                       ; begin with the first guard
  mov       r12d, [Guard_Count]                                 ; load the count
.Move_Guards_Next:
  cmp       r12d, 0                                             ; is one left?
  je        .Move_Guards_Pop_Registers                          ; no, done
  movss     xmm0, [rbx+Guard.way]                               ; forward or back
  mulss     xmm0, [Guard_Speed]                                 ; times the speed
  mulss     xmm0, [Time]                                        ; times the time
  movss     [Step], xmm0                                        ; this is the step
  mov       rcx, rbx                                            ; load address of the place
  mov       edx, [rbx+Guard.axis]                               ; load the axis
  call      Try_Move                                            ; move, if there is room
  cmp       eax, 0                                              ; was there a wall?
  jne       .Move_Guards_Touch                                  ; no, go on
  xor       dword [rbx+Guard.way], 0x80000000                   ; turn the sign
.Move_Guards_Touch:
  mov       rcx, rbx                                            ; load address of the guard
  call      Check_Touch                                         ; does it catch the player?
  add       rbx, Guard_size                                     ; go to the next guard
  dec       r12d                                                ; one guard less
  jmp       .Move_Guards_Next                                   ; repeat for all
.Move_Guards_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks if a guard has caught the player.
;
; @details The squares are compared, so no root is needed.
;
; @param   rcx  address of the guard
; @retval  None
;
Check_Touch:
.Check_Touch_Measure:
  movss     xmm0, [Player]                                      ; load column of the player
  subss     xmm0, [rcx]                                         ; how far to the side?
  mulss     xmm0, xmm0                                          ; its square
  movss     xmm1, [Player+4]                                    ; load row of the player
  subss     xmm1, [rcx+4]                                       ; how far up or down?
  mulss     xmm1, xmm1                                          ; its square
  addss     xmm0, xmm1                                          ; square of the distance
  ucomiss   xmm0, [Touch]                                       ; is it near enough?
  ja        .Check_Touch_Done                                   ; no, all is well
  mov       rax, [Start]                                        ; load the first place
  mov       [Player], rax                                       ; the player goes back there
  dec       dword [Lives]                                       ; one life less
  jnz       .Check_Touch_Done                                   ; there is one left
  mov       dword [State], LOST                                 ; the game is over
.Check_Touch_Done:
  ret                                                           ; return to caller

;
; @brief   Does one step of the game.
;
; @details Outside of the game only the space bar counts.
;
; @param   None
; @retval  None
;
Play:
.Play_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  cmp       dword [State], PLAY                                 ; is the game running?
  je        .Play_Run                                           ; yes, go there
  mov       ecx, SPACE                                          ; load the key
  call      IsKeyPressed                                        ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .Play_Pop_Registers                                 ; yes, wait
  call      Start_Game                                          ; begin
  jmp       .Play_Pop_Registers                                 ; done
.Play_Run:
  call      Read_Time                                           ; how much time has passed?
  call      Move_Player                                         ; move the player
  call      Take_Things                                         ; what is below them?
  call      Move_Guards                                         ; move the guards
.Play_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws all tiles of the map.
;
; @details A tile is one letter.
;
; @param   None
; @retval  None
;
Draw_Map:
.Draw_Map_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with tile 0
.Draw_Map_Next:
  mov       ecx, ebx                                            ; load the number of the tile
  call      Draw_Tile                                           ; draw it
  inc       ebx                                                 ; go to the next tile
  cmp       ebx, COLUMNS*ROWS                                   ; compare with the count
  jl        .Draw_Map_Next                                      ; repeat for all
.Draw_Map_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws one tile as a box.
;
; @details A table says how each letter looks.
;
; @param   ecx  number of the tile
; @retval  None
;
Draw_Tile:
.Draw_Tile_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       eax, ecx                                            ; load the number
  lea       r10, [Map]                                          ; load address of the map
  movzx     r10d, byte [r10+rax]                                ; load the letter
  lea       r11, [Looks]                                        ; begin with the first look
.Draw_Tile_Search:
  cmp       r10d, [r11+Look.letter]                             ; is it this letter?
  je        .Draw_Tile_Found                                    ; yes, draw it
  add       r11, Look_size                                      ; go to the next look
  lea       rcx, [Looks_End]                                    ; load address behind the table
  cmp       r11, rcx                                            ; compare both
  jb        .Draw_Tile_Search                                   ; look again
  jmp       .Draw_Tile_Pop_Registers                            ; this letter is not drawn
.Draw_Tile_Found:
  mov       r10d, [r11+Look.gap]                                ; load the gap
  xor       edx, edx                                            ; clear the upper half
  mov       ecx, COLUMNS                                        ; load the tiles of a row
  div       ecx                                                 ; eax is the row, edx the column
  imul      edx, edx, TILE                                      ; column in pixels
  add       edx, r10d                                           ; and the gap
  imul      eax, eax, TILE                                      ; row in pixels
  lea       eax, [rax+r10+TOP]                                  ; the gap, and the lines above
  mov       ecx, edx                                            ; load the left edge
  mov       edx, eax                                            ; load the top edge
  mov       r8d, TILE                                           ; load the size of a tile
  sub       r8d, r10d                                           ; without the gap on the left
  sub       r8d, r10d                                           ; without the gap on the right
  mov       r9d, r8d                                            ; the height is the same
  mov       eax, [r11+Look.color]                               ; load the color
  mov       [rsp+32], eax                                       ; it is place 5
  call      DrawRectangle                                       ; draw the tile
.Draw_Tile_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Draws the player or a guard.
;
; @details The place is given in pixels of the map.
;
; @param   rcx  address of the place
; @param   edx  color
; @retval  None
;
Draw_Thing:
.Draw_Thing_Push_Registers:
  sub       rsp, 56                                             ; reserve space on the stack
  mov       rax, rcx                                            ; keep the address
  mov       [rsp+32], edx                                       ; the color is place 5
  cvttss2si ecx, [rax]                                          ; load the column
  cvttss2si edx, [rax+4]                                        ; load the row
  add       edx, TOP                                            ; the map begins lower
  mov       r8d, SIZE                                           ; load the width
  mov       r9d, SIZE                                           ; load the height
  call      DrawRectangle                                       ; draw the box
.Draw_Thing_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to caller

;
; @brief   Writes a number with six digits.
;
; @details The digits are written from the back to the front.
;
; @param   ecx  the number
; @param   rdx  address of the room
; @retval  None
;
Write_Score:
.Write_Score_Start:
  mov       eax, ecx                                            ; load the number
  mov       r10, rdx                                            ; keep the address
  mov       r11d, 10                                            ; load the divisor
  mov       ecx, 5                                              ; begin with the last place
.Write_Score_Next:
  xor       edx, edx                                            ; clear the upper half
  div       r11d                                                ; take the last digit off
  add       edx, '0'                                            ; make it a letter
  mov       [r10+rcx], dl                                       ; store it
  dec       ecx                                                 ; go one place back
  jns       .Write_Score_Next                                   ; repeat until place 0 is written
  ret                                                           ; return to caller

;
; @brief   Draws one picture of the game.
;
; @details The map first, then the things, then the text.
;
; @param   None
; @retval  None
;
Draw_Game:
.Draw_Game_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 56                                             ; reserve space on the stack
  call      Draw_Map                                            ; draw all tiles
  lea       rbx, [Guards]                                       ; begin with the first guard
  mov       r12d, [Guard_Count]                                 ; load the count
.Draw_Game_Guard:
  cmp       r12d, 0                                             ; is one left?
  je        .Draw_Game_Player                                   ; no, go on
  mov       rcx, rbx                                            ; load address of the place
  mov       edx, RED                                            ; load the color
  call      Draw_Thing                                          ; draw the guard
  add       rbx, Guard_size                                     ; go to the next guard
  dec       r12d                                                ; one guard less
  jmp       .Draw_Game_Guard                                    ; repeat for all
.Draw_Game_Player:
  cmp       dword [State], TITLE                                ; is this only the title?
  je        .Draw_Game_Text                                     ; yes, there is no player
  lea       rcx, [Player]                                       ; load address of the place
  mov       edx, GREEN                                          ; load the color
  call      Draw_Thing                                          ; draw the player
.Draw_Game_Text:
  call      Draw_Top                                            ; draw points and lives
  mov       eax, [State]                                        ; load the state
  lea       r10, [Messages]                                     ; load address of the table
  mov       rcx, [r10+rax*8]                                    ; load the text for it
  cmp       rcx, 0                                              ; is there one?
  je        .Draw_Game_Pop_Registers                            ; no, done
  mov       edx, 200                                            ; load the column
  mov       r8d, 16                                             ; load the row
  mov       r9d, 20                                             ; load the size of the letters
  mov       dword [rsp+32], WHITE                               ; load the color
  call      DrawText                                            ; draw the message
.Draw_Game_Pop_Registers:
  add       rsp, 56                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws the points and the lives.
;
; @details Each life is a small box.
;
; @param   None
; @retval  None
;
Draw_Top:
.Draw_Top_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  sub       rsp, 48                                             ; reserve space on the stack
  mov       ecx, [Score]                                        ; load the points
  lea       rdx, [Digits]                                       ; load address of the room
  call      Write_Score                                         ; make a text
  lea       rcx, [Digits]                                       ; load address of the text
  mov       edx, 16                                             ; column
  mov       r8d, 16                                             ; row
  mov       r9d, 20                                             ; size of the letters
  mov       dword [rsp+32], GOLD                                ; color
  call      DrawText                                            ; draw the text
  mov       ebx, [Lives]                                        ; load the lives
.Draw_Top_Next:
  dec       ebx                                                 ; one life less
  js        .Draw_Top_Pop_Registers                             ; none is left
  imul      eax, ebx, 24                                        ; 24 pixels for each life
  mov       ecx, 600                                            ; the first one is on the right
  sub       ecx, eax                                            ; the others are left of it
  mov       edx, 16                                             ; load the top edge
  mov       r8d, 16                                             ; load the width
  mov       r9d, 16                                             ; load the height
  mov       dword [rsp+32], GREEN                               ; load the color
  call      DrawRectangle                                       ; draw one life
  jmp       .Draw_Top_Next                                      ; repeat for all
.Draw_Top_Pop_Registers:
  add       rsp, 48                                             ; release the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Runs the game until somebody closes the window.
;
; @details First one step, then one picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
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
  call      Play                                                ; one step of the game
  call      Draw_Game                                           ; one picture
  call      EndDrawing                                          ; show the picture
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      CloseWindow                                         ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 56                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                        | **What it does**                                             |
| -------- | ----------------------------------------------- | ------------------------------------------------------------ |
| 14       | `default rel`                                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 16       | `extern BeginDrawing`                           | `BeginDrawing` is not in this file. The linker finds it in a library. |
| 17       | `extern ClearBackground`                        | `ClearBackground` is not in this file. The linker finds it in a library. |
| 18       | `extern CloseWindow`                            | `CloseWindow` is not in this file. The linker finds it in a library. |
| 19       | `extern DrawRectangle`                          | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 20       | `extern DrawText`                               | `DrawText` is not in this file. The linker finds it in a library. |
| 21       | `extern EndDrawing`                             | `EndDrawing` is not in this file. The linker finds it in a library. |
| 22       | `extern GetFrameTime`                           | `GetFrameTime` is not in this file. The linker finds it in a library. |
| 23       | `extern InitWindow`                             | `InitWindow` is not in this file. The linker finds it in a library. |
| 24       | `extern IsKeyDown`                              | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 25       | `extern IsKeyPressed`                           | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 26       | `extern SetTargetFPS`                           | `SetTargetFPS` is not in this file. The linker finds it in a library. |
| 27       | `extern WindowShouldClose`                      | `WindowShouldClose` is not in this file. The linker finds it in a library. |
| 29       | `global main`                                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 31       | `WIDTH equ 640`                                 | It gives a number a name: `WIDTH` means `640` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 32       | `HEIGHT equ 400`                                | It gives a number a name: `HEIGHT` means `400` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 33       | `NIGHT equ 0xFF0E0C08`                          | It gives a number a name: `NIGHT` means `0xFF0E0C08` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 34       | `GREEN equ 0xFF88FF39`                          | It gives a number a name: `GREEN` means `0xFF88FF39` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `RED equ 0xFF3C28E6`                            | It gives a number a name: `RED` means `0xFF3C28E6` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 36       | `GOLD equ 0xFF32BEFA`                           | It gives a number a name: `GOLD` means `0xFF32BEFA` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `WHITE equ 0xFFEEF0EB`                          | It gives a number a name: `WHITE` means `0xFFEEF0EB` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `GRAY equ 0xFF5A5446`                           | It gives a number a name: `GRAY` means `0xFF5A5446` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 39       | `DARK equ 0xFF2D2A23`                           | It gives a number a name: `DARK` means `0xFF2D2A23` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 40       | `LEFT equ 263`                                  | It gives a number a name: `LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 41       | `RIGHT equ 262`                                 | It gives a number a name: `RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 42       | `UP equ 265`                                    | It gives a number a name: `UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 43       | `DOWN equ 264`                                  | It gives a number a name: `DOWN` means `264` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 44       | `SPACE equ 32`                                  | It gives a number a name: `SPACE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 45       | `TILE equ 32`                                   | It gives a number a name: `TILE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 46       | `COLUMNS equ 20`                                | It gives a number a name: `COLUMNS` means `20` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 47       | `ROWS equ 11`                                   | It gives a number a name: `ROWS` means `11` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 48       | `TOP equ 48`                                    | It gives a number a name: `TOP` means `48` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 49       | `SIZE equ 22`                                   | It gives a number a name: `SIZE` means `22` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 50       | `MARGIN equ 5`                                  | It gives a number a name: `MARGIN` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 52       | `TITLE equ 0`                                   | It gives a number a name: `TITLE` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 53       | `PLAY equ 1`                                    | It gives a number a name: `PLAY` means `1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 54       | `WON equ 2`                                     | It gives a number a name: `WON` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 55       | `LOST equ 3`                                    | It gives a number a name: `LOST` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 56       | `MOST equ 8`                                    | It gives a number a name: `MOST` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 58       | `struc Look`                                    | It begins the plan of a thing with several fields, called `Look`. It makes no bytes. NASM only counts the distances of the fields. |
| 59       | `.letter:`                                      | A name for this place inside the data.                       |
| 60       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 61       | `.gap:`                                         | A name for this place inside the data.                       |
| 62       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 63       | `.color:`                                       | A name for this place inside the data.                       |
| 64       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 65       | `endstruc`                                      | The plan ends here. NASM now also knows `Look_size`, the number of bytes of one whole thing. |
| 67       | `struc Guard`                                   | It begins the plan of a thing with several fields, called `Guard`. It makes no bytes. NASM only counts the distances of the fields. |
| 68       | `.place:`                                       | A name for this place inside the data.                       |
| 69       | `resd 2`                                        | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 70       | `.axis:`                                        | A name for this place inside the data.                       |
| 71       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 72       | `.way:`                                         | A name for this place inside the data.                       |
| 73       | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 74       | `endstruc`                                      | The plan ends here. NASM now also knows `Guard_size`, the number of bytes of one whole thing. |
| 80       | `section .data`                                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 81       | `Title:`                                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 82       | `db "Data Run", 0`                              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 83       | `Level:`                                        | A name for the memory that follows. In the code, `Level` is the address of its first byte, and `[Level]` is what lies there. |
| 84       | `db "####################"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 85       | `db "#P..#....o...#....o#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 86       | `db "#.#.#.####.#.#.##.##"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 87       | `db "#.#...#o...#...#...#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 88       | `db "#.#####.##.#####.#.#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 89       | `db "#...h.........h..#o#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 90       | `db "#.###.####.###.##..#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 91       | `db "#o#...#...v#...#...#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 92       | `db "###.#.#.##.#.#.#.#.#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 93       | `db "#...#o..#o...#...#E#"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 94       | `db "####################"`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 95       | `Looks:`                                        | A name for the memory that follows. In the code, `Looks` is the address of its first byte, and `[Looks]` is what lies there. |
| 96       | `dd '#', 1, GRAY`                               | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 97       | `dd 'o', 12, GOLD`                              | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 98       | `dd 'E', 4, DARK`                               | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 99       | `dd 'O', 4, WHITE`                              | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 100      | `Looks_End:`                                    | A name for the memory that follows. In the code, `Looks_End` is the address of its first byte, and `[Looks_End]` is what lies there. |
| 101      | `Messages:`                                     | A name for the memory that follows. In the code, `Messages` is the address of its first byte, and `[Messages]` is what lies there. |
| 102      | `dq Text_Title, 0, Text_Won, Text_Lost`         | It writes 4 numbers into memory. `dq` means 8 bytes for each number. |
| 103      | `Text_Title:`                                   | A name for the memory that follows. In the code, `Text_Title` is the address of its first byte, and `[Text_Title]` is what lies there. |
| 104      | `db "DATA RUN - PRESS SPACE", 0`                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 105      | `Text_Won:`                                     | A name for the memory that follows. In the code, `Text_Won` is the address of its first byte, and `[Text_Won]` is what lies there. |
| 106      | `db "YOU GOT IT ALL", 0`                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 107      | `Text_Lost:`                                    | A name for the memory that follows. In the code, `Text_Lost` is the address of its first byte, and `[Text_Lost]` is what lies there. |
| 108      | `db "THEY CAUGHT YOU", 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 109      | `Speed:`                                        | A name for the memory that follows. In the code, `Speed` is the address of its first byte, and `[Speed]` is what lies there. |
| 110      | `dd 120.0`                                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 111      | `Time_Most:`                                    | A name for the memory that follows. In the code, `Time_Most` is the address of its first byte, and `[Time_Most]` is what lies there. |
| 112      | `dd 0.05`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 113      | `Guard_Speed:`                                  | A name for the memory that follows. In the code, `Guard_Speed` is the address of its first byte, and `[Guard_Speed]` is what lies there. |
| 114      | `dd 90.0`                                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 115      | `Touch:`                                        | A name for the memory that follows. In the code, `Touch` is the address of its first byte, and `[Touch]` is what lies there. |
| 116      | `dd 400.0`                                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 117      | `State:`                                        | A name for the memory that follows. In the code, `State` is the address of its first byte, and `[State]` is what lies there. |
| 118      | `dd TITLE`                                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 124      | `section .bss`                                  | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 125      | `Map:`                                          | A name for the memory that follows. In the code, `Map` is the address of its first byte, and `[Map]` is what lies there. |
| 126      | `resb COLUMNS*ROWS`                             | It reserves room in memory: `COLUMNS*ROWS` times 1 byte. It is 0 when the program starts. |
| 127      | `Digits:`                                       | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 128      | `resb 8`                                        | It reserves room in memory: `8` times 1 byte. It is 0 when the program starts. |
| 129      | `alignb 8`                                      | It leaves bytes empty until the address is divisible by 8.   |
| 130      | `Exit:`                                         | A name for the memory that follows. In the code, `Exit` is the address of its first byte, and `[Exit]` is what lies there. |
| 131      | `resq 1`                                        | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 132      | `Player:`                                       | A name for the memory that follows. In the code, `Player` is the address of its first byte, and `[Player]` is what lies there. |
| 133      | `resd 2`                                        | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 134      | `Start:`                                        | A name for the memory that follows. In the code, `Start` is the address of its first byte, and `[Start]` is what lies there. |
| 135      | `resd 2`                                        | It reserves room in memory: `2` times 4 bytes. It is 0 when the program starts. |
| 136      | `Guards:`                                       | A name for the memory that follows. In the code, `Guards` is the address of its first byte, and `[Guards]` is what lies there. |
| 137      | `resb MOST*Guard_size`                          | It reserves room in memory: `MOST*Guard_size` times 1 byte. It is 0 when the program starts. |
| 138      | `Guard_Count:`                                  | A name for the memory that follows. In the code, `Guard_Count` is the address of its first byte, and `[Guard_Count]` is what lies there. |
| 139      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 140      | `Score:`                                        | A name for the memory that follows. In the code, `Score` is the address of its first byte, and `[Score]` is what lies there. |
| 141      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 142      | `Lives:`                                        | A name for the memory that follows. In the code, `Lives` is the address of its first byte, and `[Lives]` is what lies there. |
| 143      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 144      | `Chips:`                                        | A name for the memory that follows. In the code, `Chips` is the address of its first byte, and `[Chips]` is what lies there. |
| 145      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 146      | `Time:`                                         | A name for the memory that follows. In the code, `Time` is the address of its first byte, and `[Time]` is what lies there. |
| 147      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 148      | `Step:`                                         | A name for the memory that follows. In the code, `Step` is the address of its first byte, and `[Step]` is what lies there. |
| 149      | `resd 1`                                        | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 155      | `section .text`                                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 165      | `Start_Game:`                                   | The function `Start_Game` begins here. What it does: Begins a new game. |
| 166      | `.Start_Game_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Push_Registers`. |
| 167      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 168      | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 169      | `mov dword [Score], 0`                          | It copies the number 0 into the memory at the place that is called `Score` (4 bytes). The old number there is gone. No flag changes. |
| 170      | `mov dword [Lives], 3`                          | It copies the number 3 into the memory at the place that is called `Lives` (4 bytes). The old number there is gone. No flag changes. |
| 171      | `mov dword [Chips], 0`                          | It copies the number 0 into the memory at the place that is called `Chips` (4 bytes). The old number there is gone. No flag changes. |
| 172      | `mov dword [Guard_Count], 0`                    | It copies the number 0 into the memory at the place that is called `Guard_Count` (4 bytes). The old number there is gone. No flag changes. |
| 173      | `mov dword [State], PLAY`                       | It copies the number `PLAY` (that is 1) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 174      | `xor ebx, ebx`                                  | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 175      | `.Start_Game_Next:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Next`. |
| 176      | `lea r10, [Level]`                              | It works out the address of `Level` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 177      | `mov ecx, ebx`                                  | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 178      | `movzx edx, byte [r10+rbx]`                     | It copies the number in memory at the address in `r10` plus `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 179      | `call Put_Letter`                               | It calls the function `Put_Letter`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Put_Letter`. When `Put_Letter` is done, its `ret` comes back to the next line. What `Put_Letter` does: Puts one letter of the level into the map. |
| 180      | `inc ebx`                                       | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 181      | `cmp ebx, COLUMNS*ROWS`                         | It compares the number in `ebx` (4 bytes) with the number `COLUMNS*ROWS`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 182      | `jl .Start_Game_Next`                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Start_Game_Next`. If no, it simply goes on with the next line. |
| 183      | `.Start_Game_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Start_Game_Pop_Registers`. |
| 184      | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 185      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 186      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 197      | `Put_Letter:`                                   | The function `Put_Letter` begins here. What it does: Puts one letter of the level into the map. |
| 198      | `.Put_Letter_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Push_Registers`. |
| 199      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 200      | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 201      | `mov r10d, ecx`                                 | It copies the number in `ecx` into `r10d`. `ecx` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 202      | `mov r11d, edx`                                 | It copies the number in `edx` into `r11d`. `edx` keeps its number, the old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 203      | `lea rbx, [Map]`                                | It works out the address of `Map` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 204      | `add rbx, r10`                                  | It adds the number in `r10` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 205      | `mov byte [rbx], '.'`                           | It copies the letter . (code 46) into the memory at the address in `rbx` (1 byte). The old number there is gone. No flag changes. |
| 206      | `mov eax, r10d`                                 | It copies the number in `r10d` into `eax`. `r10d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 207      | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 208      | `mov ecx, COLUMNS`                              | It puts the number `COLUMNS` (that is 20) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 209      | `div ecx`                                       | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 210      | `imul edx, edx, TILE`                           | It multiplies the number in `edx` by the number `TILE` (that is 32) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 211      | `add edx, MARGIN`                               | It adds the number `MARGIN` (that is 5) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 212      | `cvtsi2ss xmm0, edx`                            | It makes a float from the whole number: it takes the number in `edx` and puts the result into `xmm0`. No flag changes. |
| 213      | `imul eax, eax, TILE`                           | It multiplies the number in `eax` by the number `TILE` (that is 32) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 214      | `add eax, MARGIN`                               | It adds the number `MARGIN` (that is 5) to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 215      | `cvtsi2ss xmm1, eax`                            | It makes a float from the whole number: it takes the number in `eax` and puts the result into `xmm1`. No flag changes. |
| 216      | `cmp r11d, 'P'`                                 | It compares the number in `r11d` (4 bytes) with the letter P (code 80). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 217      | `je .Put_Letter_Player`                         | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Player`. If no, it simply goes on with the next line. |
| 218      | `cmp r11d, 'h'`                                 | It compares the number in `r11d` (4 bytes) with the letter h (code 104). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 219      | `je .Put_Letter_Guard`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Guard`. If no, it simply goes on with the next line. |
| 220      | `cmp r11d, 'v'`                                 | It compares the number in `r11d` (4 bytes) with the letter v (code 118). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 221      | `je .Put_Letter_Guard`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Put_Letter_Guard`. If no, it simply goes on with the next line. |
| 222      | `mov [rbx], r11b`                               | It copies the number in `r11b` into the memory at the address in `rbx` (1 byte). The old number there is gone. No flag changes. |
| 223      | `cmp r11d, 'E'`                                 | It compares the number in `r11d` (4 bytes) with the letter E (code 69). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 224      | `jne .Put_Letter_Chip`                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Put_Letter_Chip`. If no, it simply goes on with the next line. |
| 225      | `mov [Exit], rbx`                               | It copies the number in `rbx` into the memory at the place that is called `Exit` (8 bytes). The old number there is gone. No flag changes. |
| 226      | `.Put_Letter_Chip:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Chip`. |
| 227      | `cmp r11d, 'o'`                                 | It compares the number in `r11d` (4 bytes) with the letter o (code 111). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 228      | `jne .Put_Letter_Pop_Registers`                 | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Put_Letter_Pop_Registers`. If no, it simply goes on with the next line. |
| 229      | `inc dword [Chips]`                             | It adds 1 to the memory at the place that is called `Chips` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 230      | `jmp .Put_Letter_Pop_Registers`                 | It jumps to `.Put_Letter_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 231      | `.Put_Letter_Player:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Player`. |
| 232      | `movss [Player], xmm0`                          | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Player`. No flag changes. |
| 233      | `movss [Player+4], xmm1`                        | It copies the float (4 bytes) in `xmm1` into the memory at the address of `Player` plus 4. No flag changes. |
| 234      | `mov rax, [Player]`                             | It goes to the memory at the place that is called `Player`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 235      | `mov [Start], rax`                              | It copies the number in `rax` into the memory at the place that is called `Start` (8 bytes). The old number there is gone. No flag changes. |
| 236      | `jmp .Put_Letter_Pop_Registers`                 | It jumps to `.Put_Letter_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 237      | `.Put_Letter_Guard:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Guard`. |
| 238      | `mov eax, [Guard_Count]`                        | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 239      | `inc dword [Guard_Count]`                       | It adds 1 to the memory at the place that is called `Guard_Count` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 240      | `imul eax, eax, Guard_size`                     | It multiplies the number in `eax` by `Guard_size` (the bytes of one whole `Guard`) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 241      | `lea rbx, [Guards]`                             | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 242      | `add rbx, rax`                                  | It adds the number in `rax` to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 243      | `movss [rbx+Guard.place], xmm0`                 | It copies the float (4 bytes) in `xmm0` into the memory at the address in `rbx` plus the distance of the field `Guard.place`. No flag changes. |
| 244      | `movss [rbx+Guard.place+4], xmm1`               | It copies the float (4 bytes) in `xmm1` into the memory at the address in `rbx` plus the distance of the field `Guard.place` plus 4. No flag changes. |
| 245      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 246      | `cmp r11d, 'v'`                                 | It compares the number in `r11d` (4 bytes) with the letter v (code 118). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 247      | `sete al`                                       | It writes 1 into `al` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 248      | `mov [rbx+Guard.axis], eax`                     | It copies the number in `eax` into the memory at the address in `rbx` plus the distance of the field `Guard.axis` (4 bytes). The old number there is gone. No flag changes. |
| 249      | `mov dword [rbx+Guard.way], __?float32?__(1.0)` | It copies the number `__?float32?__(1.0)` into the memory at the address in `rbx` plus the distance of the field `Guard.way` (4 bytes). The old number there is gone. No flag changes. |
| 250      | `.Put_Letter_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Put_Letter_Pop_Registers`. |
| 251      | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 252      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 253      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 264      | `Read_Axis:`                                    | The function `Read_Axis` begins here. What it does: Turns two keys into a direction. |
| 265      | `.Read_Axis_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Axis_Push_Registers`. |
| 266      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 267      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 268      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 269      | `mov ebx, edx`                                  | It copies the number in `edx` into `ebx`. `edx` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 270      | `call IsKeyDown`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 271      | `movzx r12d, al`                                | It copies the number in `al` (1 byte) into the larger register `r12d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 272      | `mov ecx, ebx`                                  | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 273      | `call IsKeyDown`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 274      | `movzx eax, al`                                 | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 275      | `sub eax, r12d`                                 | It subtracts the number in `r12d` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 276      | `cvtsi2ss xmm0, eax`                            | It makes a float from the whole number: it takes the number in `eax` and puts the result into `xmm0`. No flag changes. |
| 277      | `.Read_Axis_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Axis_Pop_Registers`. |
| 278      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 279      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 280      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 281      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 292      | `Find_Tile:`                                    | The function `Find_Tile` begins here. What it does: Finds the letter at a place of the map. |
| 293      | `.Find_Tile_Calculate:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Tile_Calculate`. |
| 294      | `shr ecx, 5`                                    | It moves all bits of `ecx` 5 places to the right. Zeros come in at the left. That is the same as dividing by 32, and the rest is lost. Writing to `ecx` sets the upper half of `rcx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 295      | `shr edx, 5`                                    | It moves all bits of `edx` 5 places to the right. Zeros come in at the left. That is the same as dividing by 32, and the rest is lost. Writing to `edx` sets the upper half of `rdx` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 296      | `imul edx, edx, COLUMNS`                        | It multiplies the number in `edx` by the number `COLUMNS` (that is 20) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 297      | `add edx, ecx`                                  | It adds the number in `ecx` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 298      | `lea rax, [Map]`                                | It works out the address of `Map` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 299      | `add rax, rdx`                                  | It adds the number in `rdx` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 300      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 310      | `Is_Free:`                                      | The function `Is_Free` begins here. What it does: Asks if a player or a guard can stand at a place. |
| 311      | `.Is_Free_Push_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Push_Registers`. |
| 312      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 313      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 314      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 315      | `mov rbx, rcx`                                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 316      | `xor r12d, r12d`                                | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 317      | `.Is_Free_Next:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Next`. |
| 318      | `cvttss2si ecx, [rbx]`                          | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rbx` and puts the result into `ecx`. No flag changes. |
| 319      | `cvttss2si edx, [rbx+4]`                        | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rbx` plus 4 and puts the result into `edx`. No flag changes. |
| 320      | `test r12d, 1`                                  | It looks at the bits of `r12d` where the number 1 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 321      | `jz .Is_Free_Row`                               | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Row`. If no, it simply goes on with the next line. |
| 322      | `add ecx, SIZE-1`                               | It adds the number `SIZE-1` to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 323      | `.Is_Free_Row:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Row`. |
| 324      | `test r12d, 2`                                  | It looks at the bits of `r12d` where the number 2 has a 1, and changes nothing but the flags. ZF becomes 1 if all of these bits are 0. |
| 325      | `jz .Is_Free_Look`                              | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Look`. If no, it simply goes on with the next line. |
| 326      | `add edx, SIZE-1`                               | It adds the number `SIZE-1` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 327      | `.Is_Free_Look:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Look`. |
| 328      | `call Find_Tile`                                | It calls the function `Find_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Tile`. When `Find_Tile` is done, its `ret` comes back to the next line. What `Find_Tile` does: Finds the letter at a place of the map. |
| 329      | `cmp byte [rax], '#'`                           | It compares the number in memory at the address in `rax` (1 byte) with the letter \# (code 35). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 330      | `je .Is_Free_Wall`                              | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Is_Free_Wall`. If no, it simply goes on with the next line. |
| 331      | `inc r12d`                                      | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 332      | `cmp r12d, 4`                                   | It compares the number in `r12d` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 333      | `jl .Is_Free_Next`                              | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Is_Free_Next`. If no, it simply goes on with the next line. |
| 334      | `mov eax, 1`                                    | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 335      | `jmp .Is_Free_Pop_Registers`                    | It jumps to `.Is_Free_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 336      | `.Is_Free_Wall:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Wall`. |
| 337      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 338      | `.Is_Free_Pop_Registers:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Is_Free_Pop_Registers`. |
| 339      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 340      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 341      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 342      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 353      | `Try_Move:`                                     | The function `Try_Move` begins here. What it does: Moves along one axis, if there is room. |
| 354      | `.Try_Move_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Move_Push_Registers`. |
| 355      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 356      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 357      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 358      | `lea rbx, [rcx+rdx*4]`                          | It works out the address in `rcx` plus `rdx` times 4 and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 359      | `mov r12d, [rbx]`                               | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 360      | `movss xmm0, [Step]`                            | It reads a float (4 bytes) from the memory at the place that is called `Step` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 361      | `addss xmm0, [rbx]`                             | It adds the number in memory at the address in `rbx` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 362      | `movss [rbx], xmm0`                             | It copies the float (4 bytes) in `xmm0` into the memory at the address in `rbx`. No flag changes. |
| 363      | `call Is_Free`                                  | It calls the function `Is_Free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Is_Free`. When `Is_Free` is done, its `ret` comes back to the next line. What `Is_Free` does: Asks if a player or a guard can stand at a place. |
| 364      | `cmp eax, 0`                                    | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 365      | `jne .Try_Move_Pop_Registers`                   | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Try_Move_Pop_Registers`. If no, it simply goes on with the next line. |
| 366      | `mov [rbx], r12d`                               | It copies the number in `r12d` into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 367      | `.Try_Move_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Try_Move_Pop_Registers`. |
| 368      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 369      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 370      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 371      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 381      | `Move_Player:`                                  | The function `Move_Player` begins here. What it does: Moves the player with the arrow keys. |
| 382      | `.Move_Player_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Player_Push_Registers`. |
| 383      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 384      | `mov ecx, LEFT`                                 | It puts the number `LEFT` (that is 263) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 385      | `mov edx, RIGHT`                                | It puts the number `RIGHT` (that is 262) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 386      | `call Read_Axis`                                | It calls the function `Read_Axis`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Axis`. When `Read_Axis` is done, its `ret` comes back to the next line. What `Read_Axis` does: Turns two keys into a direction. |
| 387      | `mulss xmm0, [Speed]`                           | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 388      | `mulss xmm0, [Time]`                            | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 389      | `movss [Step], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 390      | `lea rcx, [Player]`                             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 391      | `mov edx, 0`                                    | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 392      | `call Try_Move`                                 | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 393      | `mov ecx, UP`                                   | It puts the number `UP` (that is 265) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 394      | `mov edx, DOWN`                                 | It puts the number `DOWN` (that is 264) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 395      | `call Read_Axis`                                | It calls the function `Read_Axis`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Axis`. When `Read_Axis` is done, its `ret` comes back to the next line. What `Read_Axis` does: Turns two keys into a direction. |
| 396      | `mulss xmm0, [Speed]`                           | It multiplies `xmm0` by the number in memory at the place that is called `Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 397      | `mulss xmm0, [Time]`                            | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 398      | `movss [Step], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 399      | `lea rcx, [Player]`                             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 400      | `mov edx, 1`                                    | It puts the number 1 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 401      | `call Try_Move`                                 | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 402      | `.Move_Player_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Player_Pop_Registers`. |
| 403      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 404      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 414      | `Read_Time:`                                    | The function `Read_Time` begins here. What it does: Reads the time of this picture. |
| 415      | `.Read_Time_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Time_Push_Registers`. |
| 416      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 417      | `call GetFrameTime`                             | It calls the function `GetFrameTime`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `GetFrameTime`. When `GetFrameTime` is done, its `ret` comes back to the next line. What `GetFrameTime` does: gives the time of one picture. |
| 418      | `minss xmm0, [Time_Most]`                       | It compares the float in `xmm0` with the number in memory at the place that is called `Time_Most`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 419      | `movss [Time], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Time`. No flag changes. |
| 420      | `.Read_Time_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Read_Time_Pop_Registers`. |
| 421      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 422      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 432      | `Take_Things:`                                  | The function `Take_Things` begins here. What it does: Looks at the tile below the player. |
| 433      | `.Take_Things_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Push_Registers`. |
| 434      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 435      | `cvttss2si ecx, [Player]`                       | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the place that is called `Player` and puts the result into `ecx`. No flag changes. |
| 436      | `add ecx, SIZE/2`                               | It adds the number `SIZE/2` to `ecx` (4 bytes). The sum stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 437      | `cvttss2si edx, [Player+4]`                     | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address of `Player` plus 4 and puts the result into `edx`. No flag changes. |
| 438      | `add edx, SIZE/2`                               | It adds the number `SIZE/2` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 439      | `call Find_Tile`                                | It calls the function `Find_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Tile`. When `Find_Tile` is done, its `ret` comes back to the next line. What `Find_Tile` does: Finds the letter at a place of the map. |
| 440      | `cmp byte [rax], 'o'`                           | It compares the number in memory at the address in `rax` (1 byte) with the letter o (code 111). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 441      | `je .Take_Things_Chip`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Take_Things_Chip`. If no, it simply goes on with the next line. |
| 442      | `cmp byte [rax], 'O'`                           | It compares the number in memory at the address in `rax` (1 byte) with the letter O (code 79). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 443      | `jne .Take_Things_Pop_Registers`                | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Pop_Registers`. If no, it simply goes on with the next line. |
| 444      | `mov dword [State], WON`                        | It copies the number `WON` (that is 2) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 445      | `jmp .Take_Things_Pop_Registers`                | It jumps to `.Take_Things_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 446      | `.Take_Things_Chip:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Chip`. |
| 447      | `mov byte [rax], '.'`                           | It copies the letter . (code 46) into the memory at the address in `rax` (1 byte). The old number there is gone. No flag changes. |
| 448      | `add dword [Score], 10`                         | It adds the number 10 to the memory at the place that is called `Score` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 449      | `dec dword [Chips]`                             | It subtracts 1 from the memory at the place that is called `Chips` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 450      | `jnz .Take_Things_Pop_Registers`                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Pop_Registers`. If no, it simply goes on with the next line. |
| 451      | `mov rax, [Exit]`                               | It goes to the memory at the place that is called `Exit`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 452      | `mov byte [rax], 'O'`                           | It copies the letter O (code 79) into the memory at the address in `rax` (1 byte). The old number there is gone. No flag changes. |
| 453      | `.Take_Things_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Pop_Registers`. |
| 454      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 455      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 465      | `Move_Guards:`                                  | The function `Move_Guards` begins here. What it does: Moves all guards. |
| 466      | `.Move_Guards_Push_Registers:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Push_Registers`. |
| 467      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 468      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 469      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 470      | `lea rbx, [Guards]`                             | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 471      | `mov r12d, [Guard_Count]`                       | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 472      | `.Move_Guards_Next:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Next`. |
| 473      | `cmp r12d, 0`                                   | It compares the number in `r12d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 474      | `je .Move_Guards_Pop_Registers`                 | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Move_Guards_Pop_Registers`. If no, it simply goes on with the next line. |
| 475      | `movss xmm0, [rbx+Guard.way]`                   | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Guard.way` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 476      | `mulss xmm0, [Guard_Speed]`                     | It multiplies `xmm0` by the number in memory at the place that is called `Guard_Speed`. These are floats. The result stays in `xmm0`. No flag changes. |
| 477      | `mulss xmm0, [Time]`                            | It multiplies `xmm0` by the number in memory at the place that is called `Time`. These are floats. The result stays in `xmm0`. No flag changes. |
| 478      | `movss [Step], xmm0`                            | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Step`. No flag changes. |
| 479      | `mov rcx, rbx`                                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 480      | `mov edx, [rbx+Guard.axis]`                     | It goes to the memory at the address in `rbx` plus the distance of the field `Guard.axis`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 481      | `call Try_Move`                                 | It calls the function `Try_Move`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Try_Move`. When `Try_Move` is done, its `ret` comes back to the next line. What `Try_Move` does: Moves along one axis, if there is room. |
| 482      | `cmp eax, 0`                                    | It compares the number in `eax` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 483      | `jne .Move_Guards_Touch`                        | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Move_Guards_Touch`. If no, it simply goes on with the next line. |
| 484      | `xor dword [rbx+Guard.way], 0x80000000`         | It turns every bit of the memory at the address in `rbx` plus the distance of the field `Guard.way` around where the number `0x80000000` (2147483648) has a 1, and leaves the others alone. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 485      | `.Move_Guards_Touch:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Touch`. |
| 486      | `mov rcx, rbx`                                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 487      | `call Check_Touch`                              | It calls the function `Check_Touch`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Check_Touch`. When `Check_Touch` is done, its `ret` comes back to the next line. What `Check_Touch` does: Asks if a guard has caught the player. |
| 488      | `add rbx, Guard_size`                           | It adds the number `Guard_size` (the bytes of one whole `Guard`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 489      | `dec r12d`                                      | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 490      | `jmp .Move_Guards_Next`                         | It jumps to `.Move_Guards_Next`, always, without a question. The program goes on there. No flag changes. |
| 491      | `.Move_Guards_Pop_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Move_Guards_Pop_Registers`. |
| 492      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 493      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 494      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 495      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 505      | `Check_Touch:`                                  | The function `Check_Touch` begins here. What it does: Asks if a guard has caught the player. |
| 506      | `.Check_Touch_Measure:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Check_Touch_Measure`. |
| 507      | `movss xmm0, [Player]`                          | It reads a float (4 bytes) from the memory at the place that is called `Player` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 508      | `subss xmm0, [rcx]`                             | It subtracts the number in memory at the address in `rcx` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 509      | `mulss xmm0, xmm0`                              | It multiplies `xmm0` by the number in `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 510      | `movss xmm1, [Player+4]`                        | It reads a float (4 bytes) from the memory at the address of `Player` plus 4 into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 511      | `subss xmm1, [rcx+4]`                           | It subtracts the number in memory at the address in `rcx` plus 4 from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 512      | `mulss xmm1, xmm1`                              | It multiplies `xmm1` by the number in `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 513      | `addss xmm0, xmm1`                              | It adds the number in `xmm1` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 514      | `ucomiss xmm0, [Touch]`                         | It compares the float in `xmm0` with the number in memory at the place that is called `Touch`. The flags show the result as for numbers without a sign: CF is 1 if the first is smaller, ZF is 1 if they are equal, PF is 1 if one is not a number. |
| 515      | `ja .Check_Touch_Done`                          | It asks: was the first number above the second, without a sign? The flags know it: yes means CF is 0 and ZF is 0. If yes, the program goes on at `.Check_Touch_Done`. If no, it simply goes on with the next line. |
| 516      | `mov rax, [Start]`                              | It goes to the memory at the place that is called `Start`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 517      | `mov [Player], rax`                             | It copies the number in `rax` into the memory at the place that is called `Player` (8 bytes). The old number there is gone. No flag changes. |
| 518      | `dec dword [Lives]`                             | It subtracts 1 from the memory at the place that is called `Lives` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 519      | `jnz .Check_Touch_Done`                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Check_Touch_Done`. If no, it simply goes on with the next line. |
| 520      | `mov dword [State], LOST`                       | It copies the number `LOST` (that is 3) into the memory at the place that is called `State` (4 bytes). The old number there is gone. No flag changes. |
| 521      | `.Check_Touch_Done:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Check_Touch_Done`. |
| 522      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 532      | `Play:`                                         | The function `Play` begins here. What it does: Does one step of the game. |
| 533      | `.Play_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Push_Registers`. |
| 534      | `sub rsp, 40`                                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 535      | `cmp dword [State], PLAY`                       | It compares the number in memory at the place that is called `State` (4 bytes) with the number `PLAY` (that is 1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 536      | `je .Play_Run`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Play_Run`. If no, it simply goes on with the next line. |
| 537      | `mov ecx, SPACE`                                | It puts the number `SPACE` (that is 32) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 538      | `call IsKeyPressed`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. |
| 539      | `test al, al`                                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 540      | `jz .Play_Pop_Registers`                        | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Play_Pop_Registers`. If no, it simply goes on with the next line. |
| 541      | `call Start_Game`                               | It calls the function `Start_Game`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Game`. When `Start_Game` is done, its `ret` comes back to the next line. What `Start_Game` does: Begins a new game. |
| 542      | `jmp .Play_Pop_Registers`                       | It jumps to `.Play_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 543      | `.Play_Run:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Run`. |
| 544      | `call Read_Time`                                | It calls the function `Read_Time`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Read_Time`. When `Read_Time` is done, its `ret` comes back to the next line. What `Read_Time` does: Reads the time of this picture. |
| 545      | `call Move_Player`                              | It calls the function `Move_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Player`. When `Move_Player` is done, its `ret` comes back to the next line. What `Move_Player` does: Moves the player with the arrow keys. |
| 546      | `call Take_Things`                              | It calls the function `Take_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Things`. When `Take_Things` is done, its `ret` comes back to the next line. What `Take_Things` does: Looks at the tile below the player. |
| 547      | `call Move_Guards`                              | It calls the function `Move_Guards`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Guards`. When `Move_Guards` is done, its `ret` comes back to the next line. What `Move_Guards` does: Moves all guards. |
| 548      | `.Play_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Play_Pop_Registers`. |
| 549      | `add rsp, 40`                                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 550      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 560      | `Draw_Map:`                                     | The function `Draw_Map` begins here. What it does: Draws all tiles of the map. |
| 561      | `.Draw_Map_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Push_Registers`. |
| 562      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 563      | `sub rsp, 32`                                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 564      | `xor ebx, ebx`                                  | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 565      | `.Draw_Map_Next:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Next`. |
| 566      | `mov ecx, ebx`                                  | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 567      | `call Draw_Tile`                                | It calls the function `Draw_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Tile`. When `Draw_Tile` is done, its `ret` comes back to the next line. What `Draw_Tile` does: Draws one tile as a box. |
| 568      | `inc ebx`                                       | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 569      | `cmp ebx, COLUMNS*ROWS`                         | It compares the number in `ebx` (4 bytes) with the number `COLUMNS*ROWS`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 570      | `jl .Draw_Map_Next`                             | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Draw_Map_Next`. If no, it simply goes on with the next line. |
| 571      | `.Draw_Map_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Map_Pop_Registers`. |
| 572      | `add rsp, 32`                                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 573      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 574      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 584      | `Draw_Tile:`                                    | The function `Draw_Tile` begins here. What it does: Draws one tile as a box. |
| 585      | `.Draw_Tile_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Push_Registers`. |
| 586      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 587      | `mov eax, ecx`                                  | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 588      | `lea r10, [Map]`                                | It works out the address of `Map` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 589      | `movzx r10d, byte [r10+rax]`                    | It copies the number in memory at the address in `r10` plus `rax` (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 590      | `lea r11, [Looks]`                              | It works out the address of `Looks` and puts this address into `r11`. It only calculates: it does not read the memory. No flag changes. |
| 591      | `.Draw_Tile_Search:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Search`. |
| 592      | `cmp r10d, [r11+Look.letter]`                   | It compares the number in `r10d` (4 bytes) with the number in memory at the address in `r11` plus the distance of the field `Look.letter`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 593      | `je .Draw_Tile_Found`                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Tile_Found`. If no, it simply goes on with the next line. |
| 594      | `add r11, Look_size`                            | It adds the number `Look_size` (the bytes of one whole `Look`) to `r11` (8 bytes). The sum stays in `r11`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 595      | `lea rcx, [Looks_End]`                          | It works out the address of `Looks_End` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 596      | `cmp r11, rcx`                                  | It compares the number in `r11` (8 bytes) with the number in `rcx`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 597      | `jb .Draw_Tile_Search`                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Draw_Tile_Search`. If no, it simply goes on with the next line. |
| 598      | `jmp .Draw_Tile_Pop_Registers`                  | It jumps to `.Draw_Tile_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 599      | `.Draw_Tile_Found:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Found`. |
| 600      | `mov r10d, [r11+Look.gap]`                      | It goes to the memory at the address in `r11` plus the distance of the field `Look.gap`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 601      | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 602      | `mov ecx, COLUMNS`                              | It puts the number `COLUMNS` (that is 20) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 603      | `div ecx`                                       | It divides the number in `edx` and `eax` together by the number in `ecx`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 604      | `imul edx, edx, TILE`                           | It multiplies the number in `edx` by the number `TILE` (that is 32) and puts the product into `edx`. Writing to `edx` sets the upper half of `rdx` to 0. CF and OF become 1 if the product does not fit. |
| 605      | `add edx, r10d`                                 | It adds the number in `r10d` to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 606      | `imul eax, eax, TILE`                           | It multiplies the number in `eax` by the number `TILE` (that is 32) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 607      | `lea eax, [rax+r10+TOP]`                        | It works out the address in `rax` plus `r10` plus `TOP` (that is 48) and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 608      | `mov ecx, edx`                                  | It copies the number in `edx` into `ecx`. `edx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 609      | `mov edx, eax`                                  | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 610      | `mov r8d, TILE`                                 | It puts the number `TILE` (that is 32) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 611      | `sub r8d, r10d`                                 | It subtracts the number in `r10d` from `r8d` (4 bytes). The difference stays in `r8d`. Writing to `r8d` sets the upper half of `r8` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 612      | `sub r8d, r10d`                                 | It subtracts the number in `r10d` from `r8d` (4 bytes). The difference stays in `r8d`. Writing to `r8d` sets the upper half of `r8` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 613      | `mov r9d, r8d`                                  | It copies the number in `r8d` into `r9d`. `r8d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 614      | `mov eax, [r11+Look.color]`                     | It goes to the memory at the address in `r11` plus the distance of the field `Look.color`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 615      | `mov [rsp+32], eax`                             | It copies the number in `eax` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 616      | `call DrawRectangle`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 617      | `.Draw_Tile_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Tile_Pop_Registers`. |
| 618      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 619      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 630      | `Draw_Thing:`                                   | The function `Draw_Thing` begins here. What it does: Draws the player or a guard. |
| 631      | `.Draw_Thing_Push_Registers:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Thing_Push_Registers`. |
| 632      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 633      | `mov rax, rcx`                                  | It copies the number in `rcx` into `rax`. `rcx` keeps its number, the old number in `rax` is gone. No flag changes. |
| 634      | `mov [rsp+32], edx`                             | It copies the number in `edx` into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 635      | `cvttss2si ecx, [rax]`                          | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rax` and puts the result into `ecx`. No flag changes. |
| 636      | `cvttss2si edx, [rax+4]`                        | It makes a whole number from the float, with everything behind the point cut off: it takes the number in memory at the address in `rax` plus 4 and puts the result into `edx`. No flag changes. |
| 637      | `add edx, TOP`                                  | It adds the number `TOP` (that is 48) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 638      | `mov r8d, SIZE`                                 | It puts the number `SIZE` (that is 22) into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 639      | `mov r9d, SIZE`                                 | It puts the number `SIZE` (that is 22) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 640      | `call DrawRectangle`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 641      | `.Draw_Thing_Pop_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Thing_Pop_Registers`. |
| 642      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 643      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 654      | `Write_Score:`                                  | The function `Write_Score` begins here. What it does: Writes a number with six digits. |
| 655      | `.Write_Score_Start:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Write_Score_Start`. |
| 656      | `mov eax, ecx`                                  | It copies the number in `ecx` into `eax`. `ecx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 657      | `mov r10, rdx`                                  | It copies the number in `rdx` into `r10`. `rdx` keeps its number, the old number in `r10` is gone. No flag changes. |
| 658      | `mov r11d, 10`                                  | It puts the number 10 into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 659      | `mov ecx, 5`                                    | It puts the number 5 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 660      | `.Write_Score_Next:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Write_Score_Next`. |
| 661      | `xor edx, edx`                                  | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 662      | `div r11d`                                      | It divides the number in `edx` and `eax` together by the number in `r11d`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 663      | `add edx, '0'`                                  | It adds the letter 0 (code 48) to `edx` (4 bytes). The sum stays in `edx`. Writing to `edx` sets the upper half of `rdx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 664      | `mov [r10+rcx], dl`                             | It copies the number in `dl` into the memory at the address in `r10` plus `rcx` (1 byte). The old number there is gone. No flag changes. |
| 665      | `dec ecx`                                       | It subtracts 1 from `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 666      | `jns .Write_Score_Next`                         | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.Write_Score_Next`. If no, it simply goes on with the next line. |
| 667      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 677      | `Draw_Game:`                                    | The function `Draw_Game` begins here. What it does: Draws one picture of the game. |
| 678      | `.Draw_Game_Push_Registers:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Push_Registers`. |
| 679      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 680      | `push r12`                                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 681      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 682      | `call Draw_Map`                                 | It calls the function `Draw_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Map`. When `Draw_Map` is done, its `ret` comes back to the next line. What `Draw_Map` does: Draws all tiles of the map. |
| 683      | `lea rbx, [Guards]`                             | It works out the address of `Guards` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 684      | `mov r12d, [Guard_Count]`                       | It goes to the memory at the place that is called `Guard_Count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 685      | `.Draw_Game_Guard:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Guard`. |
| 686      | `cmp r12d, 0`                                   | It compares the number in `r12d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 687      | `je .Draw_Game_Player`                          | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Player`. If no, it simply goes on with the next line. |
| 688      | `mov rcx, rbx`                                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 689      | `mov edx, RED`                                  | It puts the number `RED` (that is 0xFF3C28E6) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 690      | `call Draw_Thing`                               | It calls the function `Draw_Thing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Thing`. When `Draw_Thing` is done, its `ret` comes back to the next line. What `Draw_Thing` does: Draws the player or a guard. |
| 691      | `add rbx, Guard_size`                           | It adds the number `Guard_size` (the bytes of one whole `Guard`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 692      | `dec r12d`                                      | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 693      | `jmp .Draw_Game_Guard`                          | It jumps to `.Draw_Game_Guard`, always, without a question. The program goes on there. No flag changes. |
| 694      | `.Draw_Game_Player:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Player`. |
| 695      | `cmp dword [State], TITLE`                      | It compares the number in memory at the place that is called `State` (4 bytes) with the number `TITLE` (that is 0). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 696      | `je .Draw_Game_Text`                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Text`. If no, it simply goes on with the next line. |
| 697      | `lea rcx, [Player]`                             | It works out the address of `Player` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 698      | `mov edx, GREEN`                                | It puts the number `GREEN` (that is 0xFF88FF39) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 699      | `call Draw_Thing`                               | It calls the function `Draw_Thing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Thing`. When `Draw_Thing` is done, its `ret` comes back to the next line. What `Draw_Thing` does: Draws the player or a guard. |
| 700      | `.Draw_Game_Text:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Text`. |
| 701      | `call Draw_Top`                                 | It calls the function `Draw_Top`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Top`. When `Draw_Top` is done, its `ret` comes back to the next line. What `Draw_Top` does: Draws the points and the lives. |
| 702      | `mov eax, [State]`                              | It goes to the memory at the place that is called `State`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 703      | `lea r10, [Messages]`                           | It works out the address of `Messages` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 704      | `mov rcx, [r10+rax*8]`                          | It goes to the memory at the address in `r10` plus `rax` times 8, reads 8 bytes and copies them into `rcx`. The memory keeps its number. The old number in `rcx` is gone. No flag changes. |
| 705      | `cmp rcx, 0`                                    | It compares the number in `rcx` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 706      | `je .Draw_Game_Pop_Registers`                   | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Draw_Game_Pop_Registers`. If no, it simply goes on with the next line. |
| 707      | `mov edx, 200`                                  | It puts the number 200 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 708      | `mov r8d, 16`                                   | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 709      | `mov r9d, 20`                                   | It puts the number 20 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 710      | `mov dword [rsp+32], WHITE`                     | It copies the number `WHITE` (that is 0xFFEEF0EB) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 711      | `call DrawText`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. |
| 712      | `.Draw_Game_Pop_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Game_Pop_Registers`. |
| 713      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 714      | `pop r12`                                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 715      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 716      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 726      | `Draw_Top:`                                     | The function `Draw_Top` begins here. What it does: Draws the points and the lives. |
| 727      | `.Draw_Top_Push_Registers:`                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Push_Registers`. |
| 728      | `push rbx`                                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 729      | `sub rsp, 48`                                   | It makes `rsp` 48 smaller. That takes 48 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 730      | `mov ecx, [Score]`                              | It goes to the memory at the place that is called `Score`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 731      | `lea rdx, [Digits]`                             | It works out the address of `Digits` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 732      | `call Write_Score`                              | It calls the function `Write_Score`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Write_Score`. When `Write_Score` is done, its `ret` comes back to the next line. What `Write_Score` does: Writes a number with six digits. |
| 733      | `lea rcx, [Digits]`                             | It works out the address of `Digits` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 734      | `mov edx, 16`                                   | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 735      | `mov r8d, 16`                                   | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 736      | `mov r9d, 20`                                   | It puts the number 20 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 737      | `mov dword [rsp+32], GOLD`                      | It copies the number `GOLD` (that is 0xFF32BEFA) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 738      | `call DrawText`                                 | It calls the function `DrawText`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawText`. When `DrawText` is done, its `ret` comes back to the next line. What `DrawText` does: draws text. |
| 739      | `mov ebx, [Lives]`                              | It goes to the memory at the place that is called `Lives`, reads 4 bytes and copies them into `ebx`. The memory keeps its number. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 740      | `.Draw_Top_Next:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Next`. |
| 741      | `dec ebx`                                       | It subtracts 1 from `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 742      | `js .Draw_Top_Pop_Registers`                    | It asks: was the result below 0? The flags know it: yes means SF is 1. If yes, the program goes on at `.Draw_Top_Pop_Registers`. If no, it simply goes on with the next line. |
| 743      | `imul eax, ebx, 24`                             | It multiplies the number in `ebx` by 24 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 744      | `mov ecx, 600`                                  | It puts the number 600 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 745      | `sub ecx, eax`                                  | It subtracts the number in `eax` from `ecx` (4 bytes). The difference stays in `ecx`. Writing to `ecx` sets the upper half of `rcx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 746      | `mov edx, 16`                                   | It puts the number 16 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 747      | `mov r8d, 16`                                   | It puts the number 16 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 748      | `mov r9d, 16`                                   | It puts the number 16 into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 749      | `mov dword [rsp+32], GREEN`                     | It copies the number `GREEN` (that is 0xFF88FF39) into the memory at the address in `rsp` plus 32 (4 bytes). The old number there is gone. No flag changes. |
| 750      | `call DrawRectangle`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. |
| 751      | `jmp .Draw_Top_Next`                            | It jumps to `.Draw_Top_Next`, always, without a question. The program goes on there. No flag changes. |
| 752      | `.Draw_Top_Pop_Registers:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Top_Pop_Registers`. |
| 753      | `add rsp, 48`                                   | It adds 48 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 754      | `pop rbx`                                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 755      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 765      | `main:`                                         | The function `main` begins here. What it does: Runs the game until somebody closes the window. |
| 766      | `.main_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 767      | `sub rsp, 56`                                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 768      | `mov ecx, WIDTH`                                | It puts the number `WIDTH` (that is 640) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 769      | `mov edx, HEIGHT`                               | It puts the number `HEIGHT` (that is 400) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 770      | `lea r8, [Title]`                               | It works out the address of `Title` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 771      | `call InitWindow`                               | It calls the function `InitWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `InitWindow`. When `InitWindow` is done, its `ret` comes back to the next line. What `InitWindow` does: opens a window. |
| 772      | `mov ecx, 60`                                   | It puts the number 60 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 773      | `call SetTargetFPS`                             | It calls the function `SetTargetFPS`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `SetTargetFPS`. When `SetTargetFPS` is done, its `ret` comes back to the next line. What `SetTargetFPS` does: sets the pictures per second. |
| 774      | `.main_Next:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 775      | `call WindowShouldClose`                        | It calls the function `WindowShouldClose`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `WindowShouldClose`. When `WindowShouldClose` is done, its `ret` comes back to the next line. What `WindowShouldClose` does: asks if the window should close. |
| 776      | `test al, al`                                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 777      | `jnz .main_Close`                               | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 778      | `call BeginDrawing`                             | It calls the function `BeginDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `BeginDrawing`. When `BeginDrawing` is done, its `ret` comes back to the next line. What `BeginDrawing` does: begins a new picture. |
| 779      | `mov ecx, NIGHT`                                | It puts the number `NIGHT` (that is 0xFF0E0C08) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 780      | `call ClearBackground`                          | It calls the function `ClearBackground`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `ClearBackground`. When `ClearBackground` is done, its `ret` comes back to the next line. What `ClearBackground` does: fills the whole window. |
| 781      | `call Play`                                     | It calls the function `Play`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Play`. When `Play` is done, its `ret` comes back to the next line. What `Play` does: Does one step of the game. |
| 782      | `call Draw_Game`                                | It calls the function `Draw_Game`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Game`. When `Draw_Game` is done, its `ret` comes back to the next line. What `Draw_Game` does: Draws one picture of the game. |
| 783      | `call EndDrawing`                               | It calls the function `EndDrawing`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `EndDrawing`. When `EndDrawing` is done, its `ret` comes back to the next line. What `EndDrawing` does: shows the finished picture. |
| 784      | `jmp .main_Next`                                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 785      | `.main_Close:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 786      | `call CloseWindow`                              | It calls the function `CloseWindow`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `CloseWindow`. When `CloseWindow` is done, its `ret` comes back to the next line. What `CloseWindow` does: closes the window. |
| 787      | `.main_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 788      | `xor eax, eax`                                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 789      | `add rsp, 56`                                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 790      | `ret`                                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `game` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK070
PS> nasm -f win64 game.asm
PS> gcc game.obj -o game.exe -L..\lib -lraylib -lopengl32 -lgdi32 -lwinmm
PS> gdb -q .\game.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6dbfb19f8 in main ()
(gdb) x/i $rip
=> 0x7ff6dbfb19f8 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 70 game
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 628, line 767: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb19f8 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc09ebf0     140698230320112        r8  0x6a1c40           6954048              * rip    0x7ff6dbfb19fc     <main+4>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x69ac78           6925432                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x1aba822a96f2     29388350068466         cs     0x33               51
  rdx 0x699b20           6920992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6dbfb19f8` and is now `0x7ff6dbfb19fc`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 628, line 768: `mov ecx, WIDTH`

*load the width*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb19fc <main+4>:    mov    ecx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc09ebf0     140698230320112        r8  0x6a1c40           6954048              * rip    0x7ff6dbfb1a01     <main+9>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x69ac78           6925432                eflags 0x206              [ PF IF ]
* rcx 0x280              640                    r10 0x1aba822a96f2     29388350068466         cs     0x33               51
  rdx 0x699b20           6920992                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It puts the number 640 (in hex `0x280`) into `ecx`. That fills 4 bytes. Before, `ecx` held `1`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1` and is now `0x280`. `rip` was `0x7ff6dbfb19fc` and is now `0x7ff6dbfb1a01`. The instruction is 5 bytes long (`b9 80 02 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 628, line 769: `mov edx, HEIGHT`

*load the height*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a01 <main+9>:    mov    edx,0x190
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc09ebf0     140698230320112        r8  0x6a1c40           6954048              * rip    0x7ff6dbfb1a06     <main+14>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x69ac78           6925432                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x1aba822a96f2     29388350068466         cs     0x33               51
* rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It puts the number 400 (in hex `0x190`) into `edx`. That fills 4 bytes. Before, `edx` held `0x699b20`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x699b20` and is now `0x190`. `rip` was `0x7ff6dbfb1a01` and is now `0x7ff6dbfb1a06`. The instruction is 5 bytes long (`ba 90 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 628, line 770: `lea r8, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a06 <main+14>:    lea    r8,[rip+0xa05f3]        # 0x7ff6dc052000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6dc09ebf0     140698230320112      * r8  0x7ff6dc052000     140698230005760      * rip    0x7ff6dbfb1a0d     <main+21>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x69ac78           6925432                eflags 0x206              [ PF IF ]
  rcx 0x280              640                    r10 0x1aba822a96f2     29388350068466         cs     0x33               51
  rdx 0x190              400                    r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052000` goes into `r8`. This is the address of `Title`.
- **Registers:**  `r8` was `0x6a1c40` and is now `0x7ff6dc052000`. `rip` was `0x7ff6dbfb1a06` and is now `0x7ff6dbfb1a0d`. The instruction is 7 bytes long (`4c 8d 05 f3 05 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 628, line 771: `call InitWindow`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a0d <main+21>:    call   0x7ff6dbfb1a60 <InitWindow>
(gdb) nexti
[New Thread 23384.0x3ba0]
[New Thread 23384.0x5c4c]
[New Thread 23384.0x1e08]
[New Thread 23384.0x2140]
[Thread 23384.0x2140 exited with code 0]
[New Thread 23384.0x1b88]
[New Thread 23384.0x5d24]
[New Thread 23384.0x3280]
[New Thread 23384.0x2fbc]
[Thread 23384.0x3280 exited with code 0]
[Thread 23384.0x1b88 exited with code 1]
[New Thread 23384.0x3fcc]
[New Thread 23384.0x5774]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6dbfb1a12     <main+26>
  rbx 0x7ff6dc09eab0     140698230319792      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x78dde6e5fd29f055 8709371129873690709  * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v8_half = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v4_float = {0x2, 0x80, 0x80, 0x1}, v2_double = {0x8000000002, 0x100000080}, v16_int8 = {0x2, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x1, 0x0, 0x0, 0x0}, v8_int16 = {0x2, 0x0, 0x80, 0x0, 0x80, 0x0, 0x1, 0x0}, v4_int32 = {0x2, 0x80, 0x80, 0x1}, v2_int64 = {0x8000000002, 0x100000080}, uint128 = 0x1000000800000008000000002}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `InitWindow`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6dc09ebf0` and is now `0xf893a2eefb32555e`. `rcx` was `0x280` and is now `0x78dde6e5fd29f055`. `rdx` was `0x190` and is now `0x71c18690`. `r8` was `0x7ff6dc052000` and is now `0xe3830d20`. `r9` was `0x69ac78` and is now `0xbeeb8da01859f727`. `r10` was `0x1aba822a96f2` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6dbfb1a0d` and is now `0x7ff6dbfb1a12`. The instruction is 5 bytes long (`e8 4e 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 628, line 772: `mov ecx, 60`

*60 pictures per second*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a12 <main+26>:    mov    ecx,0x3c
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6dbfb1a17     <main+31>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It puts the number 60 (in hex `0x3c`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0xfd29f055`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x78dde6e5fd29f055` and is now `0x3c`. `rip` was `0x7ff6dbfb1a12` and is now `0x7ff6dbfb1a17`. The instruction is 5 bytes long (`b9 3c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 628, line 773: `call SetTargetFPS`

*wait after each picture*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a17 <main+31>:    call   0x7ff6dbfb1b98 <SetTargetFPS>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6dbfb1a1c     <main.main_Next>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
  rcx 0x3c               60                     r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It calls a function that we did not write: `SetTargetFPS`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6dbfb1a17` and is now `0x7ff6dbfb1a1c`. The instruction is 5 bytes long (`e8 7c 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 628, line 775: `call WindowShouldClose`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a1c <main.main_Next>:    call   0x7ff6dbfb1ad5 <WindowShouldClose>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6dbfb1a21     <main.main_Next+5>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x3c               60                   * r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It calls a function that we did not write: `WindowShouldClose`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x1`. `rip` was `0x7ff6dbfb1a1c` and is now `0x7ff6dbfb1a21`. The instruction is 5 bytes long (`e8 b4 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 628, line 776: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a21 <main.main_Next+5>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6dbfb1a23     <main.main_Next+7>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0xbeeb8da01859f727 -4689498868233406681 * eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6dbfb1a21` and is now `0x7ff6dbfb1a23`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 628, line 777: `jnz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a23 <main.main_Next+7>:    jne    0x7ff6dbfb1a45 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0xe3830d20         3817016608           * rip    0x7ff6dbfb1a25     <main.main_Next+9>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x246              [ PF ZF IF ]
  rcx 0x3c               60                     r10 0x1                1                      cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb1a23` and is now `0x7ff6dbfb1a25`. The instruction is 2 bytes long (`75 20`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 628, line 778: `call BeginDrawing`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a25 <main.main_Next+9>:    call   0x7ff6dbfcb1e0 <BeginDrawing>
(gdb) nexti
(gdb) info registers
* rax 0x5ffd50           6290768              * r8  0x5ffcd0           6290640              * rip    0x7ff6dbfb1a2a     <main.main_Next+14>
  rbx 0x7ff6dc09eab0     140698230319792      * r9  0x7ff6dc0966b8     140698230286008      * eflags 0x206              [ PF IF ]
* rcx 0x5ffd50           6290768                r10 0x1                1                      cs     0x33               51
* rdx 0x5ffd10           6290704              * r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x3f800000, 0x0}, v2_double = {0x0, 0x3f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x0, 0x3f800000}, uint128 = 0x3f8000000000000000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `BeginDrawing`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5ffd50`. `rcx` was `0x3c` and is now `0x5ffd50`. `rdx` was `0x71c18690` and is now `0x5ffd10`. `r8` was `0xe3830d20` and is now `0x5ffcd0`. `r9` was `0xbeeb8da01859f727` and is now `0x7ff6dc0966b8`. `r11` was `0x94d049bb133111eb` and is now `0x5ac3750595`. `rip` was `0x7ff6dbfb1a25` and is now `0x7ff6dbfb1a2a`. The instruction is 5 bytes long (`e8 b6 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 628, line 779: `mov ecx, NIGHT`

*load the color*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a2a <main.main_Next+14>:    mov    ecx,0xff0e0c08
(gdb) stepi
(gdb) info registers
  rax 0x5ffd50           6290768                r8  0x5ffcd0           6290640              * rip    0x7ff6dbfb1a2f     <main.main_Next+19>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x7ff6dc0966b8     140698230286008        eflags 0x206              [ PF IF ]
* rcx 0xff0e0c08         4279110664             r10 0x1                1                      cs     0x33               51
  rdx 0x5ffd10           6290704                r11 0x5ac3750595       389826282901           ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6dc09eab0    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It puts the number `0xff0e0c08` into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd50`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd50` and is now `0xff0e0c08`. `rip` was `0x7ff6dbfb1a2a` and is now `0x7ff6dbfb1a2f`. The instruction is 5 bytes long (`b9 08 0c 0e ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 628, line 780: `call ClearBackground`

*fill the window*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a2f <main.main_Next+19>:    call   0x7ff6dbfcb170 <ClearBackground>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1a34     <main.main_Next+24>
  rbx 0x7ff6dc09eab0     140698230319792      * r9  0x10000            65536                * eflags 0x202              [ IF ]
* rcx 0x5ffdf0           6290928              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `ClearBackground`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5ffd50` and is now `0x0`. `rcx` was `0xff0e0c08` and is now `0x5ffdf0`. `rdx` was `0x5ffd10` and is now `0x0`. `r8` was `0x5ffcd0` and is now `0x7ffffffffffffffc`. `r9` was `0x7ff6dc0966b8` and is now `0x10000`. `r10` was `0x1` and is now `0x0`. `r11` was `0x5ac3750595` and is now `0x246`. `rip` was `0x7ff6dbfb1a2f` and is now `0x7ff6dbfb1a34`. The instruction is 5 bytes long (`e8 3c 97 01 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 628, line 781: `call Play`

*one step of the game*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a34 <main.main_Next+24>:    call   0x7ff6dbfb17d9 <Play.Play_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb17d9     <Play.Play_Push_Reg…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6dbfb1a39    0x00007ff600004100
0x5ffe58:    0x00007ff6dc09eab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6dc09eab0    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dbfb1a39`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Play`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6dbfb1a34` and is now `0x7ff6dbfb17d9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `39 1a fb db f6 7f 00 00`. As a number that is `0x7ff6dbfb1a39`.

#### Step 15 of 628, line 534: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb17d9 <Play.Play_Push_Registers>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb17dd     <Play.Play_Push_Reg…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6dbfb1a39
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff6dbfb17d9` and is now `0x7ff6dbfb17dd`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 16 of 628, line 535: `cmp dword [State], PLAY`

*is the game running?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb17dd <Play.Play_Push_Registers+4>:    cmp    DWORD PTR [rip+0xa0997],0x1        # 0x7ff6dc05217b <State>
(gdb) x/4xb 0x7ff6dc05217b
0x7ff6dc05217b <State>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb17e4     <Play.Play_Push_Reg…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6dbfb1a39
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
(gdb) x/4xb 0x7ff6dc05217b
0x7ff6dc05217b <State>:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6dc05217b`. That is the place that we call `State`. `cmp` compares the memory at `[State]`, which holds `0`, with the number `1`. Secretly it subtracts: 0 − 1 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb17dd` and is now `0x7ff6dbfb17e4`. The instruction is 7 bytes long (`83 3d 97 09 0a 00 01`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc05217b` (`State`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 17 of 628, line 536: `je .Play_Run`

*yes, go there*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb17e4 <Play.Play_Push_Registers+11>:    je     0x7ff6dbfb17fb <Play.Play_Run>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb17e6     <Play.Play_Push_Reg…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffdf0           6290928                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6dbfb1a39
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb17e4` and is now `0x7ff6dbfb17e6`. The instruction is 2 bytes long (`74 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 628, line 537: `mov ecx, SPACE`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb17e6 <Play.Play_Push_Registers+13>:    mov    ecx,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb17eb     <Play.Play_Push_Reg…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x20               32                     r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6dbfb1a39
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
```

- **What:** It puts the number 32 (in hex `0x20`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdf0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdf0` and is now `0x20`. `rip` was `0x7ff6dbfb17e6` and is now `0x7ff6dbfb17eb`. The instruction is 5 bytes long (`b9 20 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 628, line 538: `call IsKeyPressed`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb17eb <Play.Play_Push_Registers+18>:    call   0x7ff6dbfb1b54 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb17f0     <Play.Play_Push_Reg…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                   * r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6dbfb1a39
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
```

- **What:** It calls a function that we did not write: `IsKeyPressed`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x7ff6dc052348`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff6dbfb17eb` and is now `0x7ff6dbfb17f0`. The instruction is 5 bytes long (`e8 64 03 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 628, line 539: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb17f0 <Play.Play_Push_Registers+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb17f2     <Play.Play_Push_Reg…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6dbfb1a39
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6dbfb17f0` and is now `0x7ff6dbfb17f2`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 628, line 540: `jz .Play_Pop_Registers`

*yes, wait*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb17f2 <Play.Play_Push_Registers+25>:    je     0x7ff6dbfb180f <Play.Play_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb180f     <Play.Play_Pop_Regi…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x3f80000000000000
0x5ffe40:    0x000000000000002d    0x00007ff6dbfb1a39
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Play_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6dbfb17f2` and is now `0x7ff6dbfb180f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 628, line 549: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb180f <Play.Play_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1813     <Play.Play_Pop_Regi…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6dbfb1a39    0x00007ff600004100
0x5ffe58:    0x00007ff6dc09eab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6dc09eab0    0x0000000000000001
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff6dbfb180f` and is now `0x7ff6dbfb1813`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 628, line 550: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1813 <Play.Play_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1a39     <main.main_Next+29>
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
0x5ffe80:    0x0000000000000001    0x00007ff6dbfb10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6dbfb1a39`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff6dbfb1813` and is now `0x7ff6dbfb1a39`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `39 1a fb db f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 628, line 782: `call Draw_Game`

*one picture*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1a39 <main.main_Next+29>:    call   0x7ff6dbfb18f0 <Draw_Game.Draw_Game_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb18f0     <Draw_Game.Draw_Gam…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff6dbfb1a3e    0x00007ff600004100
0x5ffe58:    0x00007ff6dc09eab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6dc09eab0    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dbfb1a3e`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Game`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6dbfb1a39` and is now `0x7ff6dbfb18f0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `3e 1a fb db f6 7f 00 00`. As a number that is `0x7ff6dbfb1a3e`.

#### Step 25 of 628, line 679: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb18f0 <Draw_Game.Draw_Game_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb18f1     <Draw_Game.Draw_Gam…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff6dc09eab0    0x00007ff6dbfb1a3e
0x5ffe50:    0x00007ff600004100    0x00007ff6dc09eab0
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6dc09eab0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff6dc09eab0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6dbfb18f0` and is now `0x7ff6dbfb18f1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `b0 ea 09 dc f6 7f 00 00`. As a number that is `0x7ff6dc09eab0`.

#### Step 26 of 628, line 680: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb18f1 <Draw_Game.Draw_Game_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb18f3     <Draw_Game.Draw_Gam…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000001    0x00007ff6dc09eab0
0x5ffe48:    0x00007ff6dbfb1a3e    0x00007ff600004100
0x5ffe58:    0x00007ff6dc09eab0    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff6dbfb18f1` and is now `0x7ff6dbfb18f3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 27 of 628, line 681: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb18f3 <Draw_Game.Draw_Game_Push_Registers+3>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb18f7     <Draw_Game.Draw_Gam…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe00           0x5ffe00               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x00000000039f8540    0x00007ff6dbfb17f0
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
0x5ffe30:    0x0000000000000000    0x0000000000000001
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 56 = 6290944 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe00`. `rip` was `0x7ff6dbfb18f3` and is now `0x7ff6dbfb18f7`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 28 of 628, line 682: `call Draw_Map`

*draw all tiles*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb18f7 <Draw_Game.Draw_Game_Push_Registers+7>:    call   0x7ff6dbfb1814 <Draw_Map.Draw_Map_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1814     <Draw_Map.Draw_Map_…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff6dbfb18fc    0x0000000000000000
0x5ffe08:    0x0000000000000000    0x00000000039f8540
0x5ffe18:    0x00007ff6dbfb17f0    0x0000000003a29c90
0x5ffe28:    0x0000000000000001    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dbfb18fc`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Map`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe00` and is now `0x5ffdf8`. `rip` was `0x7ff6dbfb18f7` and is now `0x7ff6dbfb1814`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf8`, holds `fc 18 fb db f6 7f 00 00`. As a number that is `0x7ff6dbfb18fc`.

#### Step 29 of 628, line 562: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1814 <Draw_Map.Draw_Map_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1815     <Draw_Map.Draw_Map_…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x00000000039f8540    0x00007ff6dbfb17f0
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffdf8` becomes `0x5ffdf0`. Then the number `0x7ff6dc09eab0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffdf8` and is now `0x5ffdf0`. `rip` was `0x7ff6dbfb1814` and is now `0x7ff6dbfb1815`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdf0`, holds `b0 ea 09 dc f6 7f 00 00`. As a number that is `0x7ff6dc09eab0`.

#### Step 30 of 628, line 563: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1815 <Draw_Map.Draw_Map_Push_Registers+1>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1819     <Draw_Map.Draw_Map_…
  rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6290928 (in hex `0x5ffdf0`). The processor calculates 6290928 − 32 = 6290896 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdf0` and is now `0x5ffdd0`. `rip` was `0x7ff6dbfb1815` and is now `0x7ff6dbfb1819`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 31 of 628, line 564: `xor ebx, ebx`

*begin with tile 0*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1819 <Draw_Map.Draw_Map_Push_Registers+5>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb181b     <Draw_Map.Draw_Map_…
* rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x20               32                     r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0xdc09eab0` (with a sign that is -603329872).
- **Registers:**  `rbx` was `0x7ff6dc09eab0` and is now `0x0`. `rip` was `0x7ff6dbfb1819` and is now `0x7ff6dbfb181b`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 628, line 566: `mov ecx, ebx`

*load the number of the tile*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb181b <Draw_Map.Draw_Map_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb181d     <Draw_Map.Draw_Map_…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x0                0                      r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0`. Before, `ecx` held 32 (in hex `0x20`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x20` and is now `0x0`. `rip` was `0x7ff6dbfb181b` and is now `0x7ff6dbfb181d`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 628, line 567: `call Draw_Tile`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb181d <Draw_Map.Draw_Map_Next+2>:    call   0x7ff6dbfb1832 <Draw_Tile.Draw_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1832     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x0                0                      r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff6dbfb1822    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x0000000009569048    0x00007ff6dc09eab0
0x5ffdf8:    0x00007ff6dbfb18fc    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dbfb1822`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdc8`. `rip` was `0x7ff6dbfb181d` and is now `0x7ff6dbfb1832`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc8`, holds `22 18 fb db f6 7f 00 00`. As a number that is `0x7ff6dbfb1822`.

#### Step 34 of 628, line 586: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1832 <Draw_Tile.Draw_Tile_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1836     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `rsp` held 6290888 (in hex `0x5ffdc8`). The processor calculates 6290888 − 56 = 6290832 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffd90`. `rip` was `0x7ff6dbfb1832` and is now `0x7ff6dbfb1836`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 35 of 628, line 587: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1836 <Draw_Tile.Draw_Tile_Push_Registers+4>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1838     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x7ff6dc052348     140698230006600        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6dbfb1836` and is now `0x7ff6dbfb1838`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 628, line 588: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1838 <Draw_Tile.Draw_Tile_Push_Registers+6>:    lea    r10,[rip+0xe17f1]        # 0x7ff6dc093030 <Map>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb183f     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                    * r10 0x7ff6dc093030     140698230272048        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc093030` goes into `r10`.
- **Registers:**  `r10` was `0x7ff6dc052348` and is now `0x7ff6dc093030`. `rip` was `0x7ff6dbfb1838` and is now `0x7ff6dbfb183f`. The instruction is 7 bytes long (`4c 8d 15 f1 17 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 628, line 589: `movzx r10d, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb183f <Draw_Tile.Draw_Tile_Push_Registers+13>:    movzx  r10d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7ff6dc093030
0x7ff6dc093030 <Map>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1844     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                    * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/1xb 0x7ff6dc093030
0x7ff6dc093030 <Map>:    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff6dc093030` and `rax` holds `0`. It calculates `r10+rax` and gets `0x7ff6dc093030`. It takes the small number `0` from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x7ff6dc093030` and is now `0x0`. `rip` was `0x7ff6dbfb183f` and is now `0x7ff6dbfb1844`. The instruction is 5 bytes long (`45 0f b6 14 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc093030`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 38 of 628, line 590: `lea r11, [Looks]`

*begin with the first look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1844 <Draw_Tile.Draw_Tile_Push_Registers+18>:    lea    r11,[rip+0xa089a]        # 0x7ff6dc0520e5 <Looks>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc0520e5     140698230005989        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc0520e5` goes into `r11`. This is the address of `Looks`.
- **Registers:**  `r11` was `0x1` and is now `0x7ff6dc0520e5`. `rip` was `0x7ff6dbfb1844` and is now `0x7ff6dbfb184b`. The instruction is 7 bytes long (`4c 8d 1d 9a 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc0520e5
0x7ff6dc0520e5 <Looks>:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520e5     140698230005989        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc0520e5
0x7ff6dc0520e5 <Looks>:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc0520e5`. That is the address: `0x7ff6dc0520e5`. That is the place that we call `Looks`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 35 (in hex `0x23`). Secretly it subtracts: 0 − 35 = -35. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc0520e5` (`Looks`): `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 40 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520e5     140698230005989        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x0                0                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc0520e5`. The processor calculates 0x7ff6dc0520e5 + 12 = 0x7ff6dc0520f1 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc0520e5` and is now `0x7ff6dc0520f1`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
* rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rcx` was `0x0` and is now `0x7ff6dc052115`. `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc0520f1`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc0520f1 − 0x7ff6dc052115 = -36. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb184b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc0520f1
0x7ff6dc0520f1 <Looks+12>:    0x6f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc0520f1
0x7ff6dc0520f1 <Looks+12>:    0x6f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc0520f1`. That is the address: `0x7ff6dc0520f1`. That is the place that we call `Looks+12`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 111 (in hex `0x6f`). Secretly it subtracts: 0 − 111 = -111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc0520f1` (`Looks+12`): `6f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 111 (in hex `0x6f`).

#### Step 46 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc0520f1`. The processor calculates 0x7ff6dc0520f1 + 12 = 0x7ff6dc0520fd and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc0520f1` and is now `0x7ff6dc0520fd`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc0520fd`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc0520fd − 0x7ff6dc052115 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb184b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc0520fd
0x7ff6dc0520fd <Looks+24>:    0x45    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc0520fd
0x7ff6dc0520fd <Looks+24>:    0x45    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc0520fd`. That is the address: `0x7ff6dc0520fd`. That is the place that we call `Looks+24`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 69 (in hex `0x45`). Secretly it subtracts: 0 − 69 = -69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc0520fd` (`Looks+24`): `45 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 69 (in hex `0x45`).

#### Step 52 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc0520fd`. The processor calculates 0x7ff6dc0520fd + 12 = 0x7ff6dc052109 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc0520fd` and is now `0x7ff6dc052109`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x216              [ PF AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc052109`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc052109 − 0x7ff6dc052115 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb184b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc052109
0x7ff6dc052109 <Looks+36>:    0x4f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc052109
0x7ff6dc052109 <Looks+36>:    0x4f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc052109`. That is the address: `0x7ff6dc052109`. That is the place that we call `Looks+36`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 79 (in hex `0x4f`). Secretly it subtracts: 0 − 79 = -79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc052109` (`Looks+36`): `4f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 79 (in hex `0x4f`).

#### Step 58 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc052109`. The processor calculates 0x7ff6dc052109 + 12 = 0x7ff6dc052115 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc052109` and is now `0x7ff6dc052115`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc052115`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc052115 − 0x7ff6dc052115 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1860     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb1860`. The instruction is 2 bytes long (`72 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 628, line 598: `jmp .Draw_Tile_Pop_Registers`

*this letter is not drawn*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1860 <Draw_Tile.Draw_Tile_Search+21>:    jmp    0x7ff6dbfb189d <Draw_Tile.Draw_Tile_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb189d     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** This jump asks nothing. It always goes to `.Draw_Tile_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6dbfb1860` and is now `0x7ff6dbfb189d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 628, line 618: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb189d <Draw_Tile.Draw_Tile_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb18a1     <Draw_Tile.Draw_Til…
  rbx 0x0                0                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff6dbfb1822    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x0000000009569048    0x00007ff6dc09eab0
0x5ffdf8:    0x00007ff6dbfb18fc    0x0000000000000000
```

- **What:** `rsp` held 6290832 (in hex `0x5ffd90`). The processor calculates 6290832 + 56 = 6290888 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffd90` and is now `0x5ffdc8`. `rip` was `0x7ff6dbfb189d` and is now `0x7ff6dbfb18a1`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 65 of 628, line 619: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb18a1 <Draw_Tile.Draw_Tile_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1822     <Draw_Map.Draw_Map_…
  rbx 0x0                0                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6dbfb1822`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdd0`. `rip` was `0x7ff6dbfb18a1` and is now `0x7ff6dbfb1822`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc8`. There stood `22 18 fb db f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 66 of 628, line 568: `inc ebx`

*go to the next tile*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1822 <Draw_Map.Draw_Map_Next+7>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1824     <Draw_Map.Draw_Map_…
* rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff6dbfb1822` and is now `0x7ff6dbfb1824`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 628, line 569: `cmp ebx, COLUMNS*ROWS`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1824 <Draw_Map.Draw_Map_Next+9>:    cmp    ebx,0xdc
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb182a     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 220 (in hex `0xdc`). Secretly it subtracts: 1 − 220 = -219. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb1824` and is now `0x7ff6dbfb182a`. The instruction is 6 bytes long (`81 fb dc 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 628, line 570: `jl .Draw_Map_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb182a <Draw_Map.Draw_Map_Next+15>:    jl     0x7ff6dbfb181b <Draw_Map.Draw_Map_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb181b     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Map_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb182a` and is now `0x7ff6dbfb181b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 628, line 566: `mov ecx, ebx`

*load the number of the tile*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb181b <Draw_Map.Draw_Map_Next>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb181d     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
* rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. Before, `ecx` held `0xdc052115`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7ff6dc052115` and is now `0x1`. `rip` was `0x7ff6dbfb181b` and is now `0x7ff6dbfb181d`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 628, line 567: `call Draw_Tile`

*draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb181d <Draw_Map.Draw_Map_Next+2>:    call   0x7ff6dbfb1832 <Draw_Tile.Draw_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1832     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff6dbfb1822    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x0000000009569048    0x00007ff6dc09eab0
0x5ffdf8:    0x00007ff6dbfb18fc    0x0000000000000000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6dbfb1822`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdc8`. `rip` was `0x7ff6dbfb181d` and is now `0x7ff6dbfb1832`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffdc8`, holds `22 18 fb db f6 7f 00 00`. As a number that is `0x7ff6dbfb1822`.

#### Step 71 of 628, line 586: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1832 <Draw_Tile.Draw_Tile_Push_Registers>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1836     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `rsp` held 6290888 (in hex `0x5ffdc8`). The processor calculates 6290888 − 56 = 6290832 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffd90`. `rip` was `0x7ff6dbfb1832` and is now `0x7ff6dbfb1836`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 72 of 628, line 587: `mov eax, ecx`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1836 <Draw_Tile.Draw_Tile_Push_Registers+4>:    mov    eax,ecx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1838     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It copies 4 bytes from `ecx` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff6dbfb1836` and is now `0x7ff6dbfb1838`. The instruction is 2 bytes long (`89 c8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 628, line 588: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1838 <Draw_Tile.Draw_Tile_Push_Registers+6>:    lea    r10,[rip+0xe17f1]        # 0x7ff6dc093030 <Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb183f     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x7ff6dc093030     140698230272048        cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc093030` goes into `r10`.
- **Registers:**  `r10` was `0x0` and is now `0x7ff6dc093030`. `rip` was `0x7ff6dbfb1838` and is now `0x7ff6dbfb183f`. The instruction is 7 bytes long (`4c 8d 15 f1 17 0e 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 628, line 589: `movzx r10d, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb183f <Draw_Tile.Draw_Tile_Push_Registers+13>:    movzx  r10d,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x7ff6dc093031
0x7ff6dc093031 <Map+1>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1844     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                    * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/1xb 0x7ff6dc093031
0x7ff6dc093031 <Map+1>:    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x7ff6dc093030` and `rax` holds `1`. It calculates `r10+rax` and gets `0x7ff6dc093031`. It takes the small number `0` from the memory at `[r10+rax]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x7ff6dc093030` and is now `0x0`. `rip` was `0x7ff6dbfb183f` and is now `0x7ff6dbfb1844`. The instruction is 5 bytes long (`45 0f b6 14 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc093031`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 75 of 628, line 590: `lea r11, [Looks]`

*begin with the first look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1844 <Draw_Tile.Draw_Tile_Push_Registers+18>:    lea    r11,[rip+0xa089a]        # 0x7ff6dc0520e5 <Looks>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc0520e5     140698230005989        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc0520e5` goes into `r11`. This is the address of `Looks`.
- **Registers:**  `r11` was `0x7ff6dc052115` and is now `0x7ff6dc0520e5`. `rip` was `0x7ff6dbfb1844` and is now `0x7ff6dbfb184b`. The instruction is 7 bytes long (`4c 8d 1d 9a 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc0520e5
0x7ff6dc0520e5 <Looks>:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520e5     140698230005989        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc0520e5
0x7ff6dc0520e5 <Looks>:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc0520e5`. That is the address: `0x7ff6dc0520e5`. That is the place that we call `Looks`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 35 (in hex `0x23`). Secretly it subtracts: 0 − 35 = -35. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc0520e5` (`Looks`): `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 77 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520e5     140698230005989        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x1                1                      r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc0520e5`. The processor calculates 0x7ff6dc0520e5 + 12 = 0x7ff6dc0520f1 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc0520e5` and is now `0x7ff6dc0520f1`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
* rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6dc052115`. `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc0520f1`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc0520f1 − 0x7ff6dc052115 = -36. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb184b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc0520f1
0x7ff6dc0520f1 <Looks+12>:    0x6f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc0520f1
0x7ff6dc0520f1 <Looks+12>:    0x6f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc0520f1`. That is the address: `0x7ff6dc0520f1`. That is the place that we call `Looks+12`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 111 (in hex `0x6f`). Secretly it subtracts: 0 − 111 = -111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc0520f1` (`Looks+12`): `6f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 111 (in hex `0x6f`).

#### Step 83 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520f1     140698230006001        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc0520f1`. The processor calculates 0x7ff6dc0520f1 + 12 = 0x7ff6dc0520fd and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc0520f1` and is now `0x7ff6dc0520fd`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc0520fd`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc0520fd − 0x7ff6dc052115 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb184b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc0520fd
0x7ff6dc0520fd <Looks+24>:    0x45    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc0520fd
0x7ff6dc0520fd <Looks+24>:    0x45    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc0520fd`. That is the address: `0x7ff6dc0520fd`. That is the place that we call `Looks+24`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 69 (in hex `0x45`). Secretly it subtracts: 0 − 69 = -69. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc0520fd` (`Looks+24`): `45 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 69 (in hex `0x45`).

#### Step 89 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc0520fd     140698230006013        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc0520fd`. The processor calculates 0x7ff6dc0520fd + 12 = 0x7ff6dc052109 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc0520fd` and is now `0x7ff6dc052109`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x216              [ PF AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc052109`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc052109 − 0x7ff6dc052115 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x283              [ CF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Tile_Search`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb184b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 628, line 592: `cmp r10d, [r11+Look.letter]`

*is it this letter?*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>:    cmp    r10d,DWORD PTR [r11]
(gdb) x/4xb 0x7ff6dc052109
0x7ff6dc052109 <Looks+36>:    0x4f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb184e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
(gdb) x/4xb 0x7ff6dc052109
0x7ff6dc052109 <Looks+36>:    0x4f    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r11` holds `0x7ff6dc052109`. That is the address: `0x7ff6dc052109`. That is the place that we call `Looks+36`. `cmp` compares `r10d`, which holds `0`, with the memory at `[r11+Look.letter]`, which holds 79 (in hex `0x4f`). Secretly it subtracts: 0 − 79 = -79. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb184b` and is now `0x7ff6dbfb184e`. The instruction is 3 bytes long (`45 3b 13`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6dc052109` (`Looks+36`): `4f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 79 (in hex `0x4f`).

#### Step 95 of 628, line 593: `je .Draw_Tile_Found`

*yes, draw it*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb184e <Draw_Tile.Draw_Tile_Search+3>:    je     0x7ff6dbfb1862 <Draw_Tile.Draw_Tile_Found>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1850     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052109     140698230006025        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb184e` and is now `0x7ff6dbfb1850`. The instruction is 2 bytes long (`74 12`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 628, line 594: `add r11, Look_size`

*go to the next look*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1850 <Draw_Tile.Draw_Tile_Search+5>:    add    r11,0xc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1854     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x212              [ AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `r11` held `0x7ff6dc052109`. The processor calculates 0x7ff6dc052109 + 12 = 0x7ff6dc052115 and puts the result into `r11`.
- **Registers:**  `r11` was `0x7ff6dc052109` and is now `0x7ff6dc052115`. `rip` was `0x7ff6dbfb1850` and is now `0x7ff6dbfb1854`. The instruction is 4 bytes long (`49 83 c3 0c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 628, line 595: `lea rcx, [Looks_End]`

*load address behind the table*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1854 <Draw_Tile.Draw_Tile_Search+9>:    lea    rcx,[rip+0xa08ba]        # 0x7ff6dc052115 <Messages>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185b     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x212              [ AF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6dc052115` goes into `rcx`. This is the address of `Messages`.
- **Registers:**  `rip` was `0x7ff6dbfb1854` and is now `0x7ff6dbfb185b`. The instruction is 7 bytes long (`48 8d 0d ba 08 0a 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 628, line 596: `cmp r11, rcx`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185b <Draw_Tile.Draw_Tile_Search+16>:    cmp    r11,rcx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb185e     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** `cmp` compares `r11`, which holds `0x7ff6dc052115`, with `rcx`, which holds `0x7ff6dc052115`. Secretly it subtracts: 0x7ff6dc052115 − 0x7ff6dc052115 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb185b` and is now `0x7ff6dbfb185e`. The instruction is 3 bytes long (`49 39 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 628, line 597: `jb .Draw_Tile_Search`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb185e <Draw_Tile.Draw_Tile_Search+19>:    jb     0x7ff6dbfb184b <Draw_Tile.Draw_Tile_Search>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1860     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6dbfb185e` and is now `0x7ff6dbfb1860`. The instruction is 2 bytes long (`72 eb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 628, line 598: `jmp .Draw_Tile_Pop_Registers`

*this letter is not drawn*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1860 <Draw_Tile.Draw_Tile_Search+21>:    jmp    0x7ff6dbfb189d <Draw_Tile.Draw_Tile_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb189d     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffd90           0x5ffd90               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffd90:    0x0000000000000001    0x00007ffc2483401a
0x5ffda0:    0x00007ff6dc09eab8    0x0000000000000000
0x5ffdb0:    0x0000000003a29c90    0x0000000000000001
0x5ffdc0:    0x0000000003a29c90    0x00007ff6dbfb1822
```

- **What:** This jump asks nothing. It always goes to `.Draw_Tile_Pop_Registers`. That stands further down, so the lines in between are skipped. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6dbfb1860` and is now `0x7ff6dbfb189d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 628, line 618: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb189d <Draw_Tile.Draw_Tile_Pop_Registers>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb18a1     <Draw_Tile.Draw_Til…
  rbx 0x1                1                      r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdc8           0x5ffdc8               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdc8:    0x00007ff6dbfb1822    0x0000000000000423
0x5ffdd8:    0x00000000005ffdf0    0x0000000000000000
0x5ffde8:    0x0000000009569048    0x00007ff6dc09eab0
0x5ffdf8:    0x00007ff6dbfb18fc    0x0000000000000000
```

- **What:** `rsp` held 6290832 (in hex `0x5ffd90`). The processor calculates 6290832 + 56 = 6290888 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffd90` and is now `0x5ffdc8`. `rip` was `0x7ff6dbfb189d` and is now `0x7ff6dbfb18a1`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 102 of 628, line 619: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb18a1 <Draw_Tile.Draw_Tile_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1822     <Draw_Map.Draw_Map_…
  rbx 0x1                1                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6dbfb1822`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffdc8` and is now `0x5ffdd0`. `rip` was `0x7ff6dbfb18a1` and is now `0x7ff6dbfb1822`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdc8`. There stood `22 18 fb db f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 103 of 628, line 568: `inc ebx`

*go to the next tile*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1822 <Draw_Map.Draw_Map_Next+7>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1824     <Draw_Map.Draw_Map_…
* rbx 0x2                2                      r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff6dbfb1822` and is now `0x7ff6dbfb1824`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 628, line 569: `cmp ebx, COLUMNS*ROWS`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1824 <Draw_Map.Draw_Map_Next+9>:    cmp    ebx,0xdc
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb182a     <Draw_Map.Draw_Map_…
  rbx 0x2                2                      r9  0x10000            65536                * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 220 (in hex `0xdc`). Secretly it subtracts: 2 − 220 = -218. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6dbfb1824` and is now `0x7ff6dbfb182a`. The instruction is 6 bytes long (`81 fb dc 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 628, line 570: `jl .Draw_Map_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb182a <Draw_Map.Draw_Map_Next+15>:    jl     0x7ff6dbfb181b <Draw_Map.Draw_Map_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb181b     <Draw_Map.Draw_Map_…
  rbx 0x2                2                      r9  0x10000            65536                  eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffdd0           0x5ffdd0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdd0:    0x0000000000000423    0x00000000005ffdf0
0x5ffde0:    0x0000000000000000    0x0000000009569048
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_Map_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6dbfb182a` and is now `0x7ff6dbfb181b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```powershell
(gdb) tbreak *main-460
(gdb) continue
```

#### Step 106 of 628, line 572: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb182c <Draw_Map.Draw_Map_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1830     <Draw_Map.Draw_Map_…
  rbx 0xdc               220                    r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf0           0x5ffdf0               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf0:    0x00007ff6dc09eab0    0x00007ff6dbfb18fc
0x5ffe00:    0x0000000000000000    0x0000000000000000
0x5ffe10:    0x00000000039f8540    0x00007ff6dbfb17f0
0x5ffe20:    0x0000000003a29c90    0x0000000000000001
```

- **What:** `rsp` held 6290896 (in hex `0x5ffdd0`). The processor calculates 6290896 + 32 = 6290928 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffdd0` and is now `0x5ffdf0`. `rip` was `0x7ff6dbfb182c` and is now `0x7ff6dbfb1830`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 107 of 628, line 573: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6dbfb1830 <Draw_Map.Draw_Map_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xdb               219                    r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6dbfb1831     <Draw_Map.Draw_Map_…
* rbx 0x7ff6dc09eab0     140698230319792        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x7ff6dc052115     140698230006037        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x7ff6dc052115     140698230006037        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x699b20           6920992                es     0x2b               43
  rbp 0x7ff6dc09eab8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffdf8           0x5ffdf8               r15 0x6996b0           6919856                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffdf8:    0x00007ff6dbfb18fc    0x0000000000000000
0x5ffe08:    0x0000000000000000    0x00000000039f8540
0x5ffe18:    0x00007ff6dbfb17f0    0x0000000003a29c90
0x5ffe28:    0x0000000000000001    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6dc09eab0`. Then `rsp` becomes 8 larger: `0x5ffdf0` becomes `0x5ffdf8`.
- **Registers:**  `rbx` was `0xdc` and is now `0x7ff6dc09eab0`. `rsp` was `0x5ffdf0` and is now `0x5ffdf8`. `rip` was `0x7ff6dbfb1830` and is now `0x7ff6dbfb1831`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffdf0`. There stood `b0 ea 09 dc f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**This page shows the steps 129 to 150 of the 648 steps of `clock`.** You find all of them in the extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf).

**This page shows the steps 1 to 107 of the 628 steps of `game`.** You find all of them in the extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf).

---

## More Programs

The extra book [49-game2d.pdf](../textbook/steps/49-game2d.pdf) shows the steps of the other programs of this chapter, too: `broken` (933), `fixed` (1014), `gold` (648), `hunt` (669), `key` (664), `record` (688).

[Back to Week 70](WEEK070.md)
