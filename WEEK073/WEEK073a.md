# Week 73a: Every Line and Every Step in GDB

This is the second notebook of [Week 73](WEEK073.md), *Angles, Sine and Cosine: Calculating Them Yourself and Going Back*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 72a](../WEEK072/WEEK072a.md) has stopped. There you also find the source code of `table`, and the way into `gdb`.

#### Step 20 of 187, line 82: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b9 <main.main_Next+93>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614bd     <main.main_Next+97>
* rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x7ff6d087b013`. The processor calculates 0x7ff6d087b013 + 4 = 0x7ff6d087b017 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6d087b013` and is now `0x7ff6d087b017`. `rip` was `0x7ff6d07614b9` and is now `0x7ff6d07614bd`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 187, line 83: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d07614bd <main.main_Next+97>:    lea    rax,[rip+0x119b73]        # 0x7ff6d087b037 <Angles_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c4     <main.main_Next+104>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b037` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6d087b037`. `rip` was `0x7ff6d07614bd` and is now `0x7ff6d07614c4`. The instruction is 7 bytes long (`48 8d 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 187, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c4 <main.main_Next+104>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c7     <main.main_Next+107>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6d087b017`, with `rax`, which holds `0x7ff6d087b037`. Secretly it subtracts: 0x7ff6d087b017 − 0x7ff6d087b037 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d07614c4` and is now `0x7ff6d07614c7`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 187, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c7 <main.main_Next+107>:    jb     0x7ff6d076145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145c     <main.main_Next>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d07614c7` and is now `0x7ff6d076145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b017
0x7ff6d087b017 <Angles+4>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
* rax 0x41f00000         1106247680             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b017
0x7ff6d087b017 <Angles+4>:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b017`. That is the address: `0x7ff6d087b017`. That is the place that we call `Angles+4`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x41f00000`. Before, `eax` held `0xd087b037`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d087b037` and is now `0x41f00000`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b017` (`Angles+4`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a number that is `0x41f00000`.

#### Step 25 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41f00000         1106247680             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x41f00000`. Before, the memory at `[Now]` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0030` were `00 00 00 00` and are now `00 00 f0 41`. The lowest byte stands first. As a number that is `0x41f00000`.

#### Step 26 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b017
0x7ff6d087b017 <Angles+4>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x41f00000         1106247680             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b017
0x7ff6d087b017 <Angles+4>:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b017`. That is the address: `0x7ff6d087b017`. That is the place that we call `Angles+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 30. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b017` (`Angles+4`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 27 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f747645, 0x0, 0x0, 0x0}, v2_double = {0x3f747645, 0x0}, v16_int8 = {0x45, 0x76, 0x74, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f747645, 0x0, 0x0, 0x0}, v2_int64 = {0x3f747645, 0x0}, uint128 = 0x3f747645}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3e8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3e8c5e23, 0x0}, uint128 = 0x3e8c5e23}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.5. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x41f00000` and is now `0x0`. `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.5.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0034` were `00 00 00 00` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 29 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b017
0x7ff6d087b017 <Angles+4>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b017
0x7ff6d087b017 <Angles+4>:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41f00000, 0x0, 0x0, 0x0}, v2_double = {0x41f00000, 0x0}, v16_int8 = {0x0, 0x0, 0xf0, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x41f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41f00000, 0x0, 0x0, 0x0}, v2_int64 = {0x41f00000, 0x0}, uint128 = 0x41f00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b017`. That is the address: `0x7ff6d087b017`. That is the place that we call `Angles+4`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 30. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b017` (`Angles+4`): `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 30 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_double = {0x3f53b5d6, 0x0}, v16_int8 = {0xd6, 0xb5, 0x53, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f53b5d6, 0x0}, uint128 = 0x3f53b5d6}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3f8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3f8c5e23, 0x0}, uint128 = 0x3f8c5e23}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.8660254. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 187, line 73: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076147e <main.main_Next+34>:    movss  DWORD PTR [rip+0x16ebb2],xmm0        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761486     <main.main_Next+42>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.8660254.
- **Registers:**  `rip` was `0x7ff6d076147e` and is now `0x7ff6d0761486`. The instruction is 8 bytes long (`f3 0f 11 05 b2 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0038` were `1e 00 80 3f` and are now `d8 b3 5d 3f`. The lowest byte stands first. As a float that is 0.8660254.

#### Step 32 of 187, line 74: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d0761486 <main.main_Next+42>:    lea    rcx,[rip+0x119b73]        # 0x7ff6d087b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076148d     <main.main_Next+49>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6d087b000`. `rip` was `0x7ff6d0761486` and is now `0x7ff6d076148d`. The instruction is 7 bytes long (`48 8d 0d 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 187, line 75: `cvtss2sd xmm1, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076148d <main.main_Next+49>:    cvtss2sd xmm1,DWORD PTR [rip+0x16eb9b]        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761495     <main.main_Next+57>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xf0    0x41
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It makes a double (8 bytes) from the float 30. The result is 30. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076148d` and is now `0x7ff6d0761495`. The instruction is 8 bytes long (`f3 0f 5a 0d 9b eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0030`: `00 00 f0 41`. The lowest byte stands first. Reading does not change them. As a float that is 30.

#### Step 34 of 187, line 76: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d0761495 <main.main_Next+57>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076149a     <main.main_Next+62>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x403e000000000000 4629137466983448576    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x403e0000, 0x0, 0x0}, v2_double = {0x403e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x403e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x403e0000, 0x0, 0x0}, v2_int64 = {0x403e000000000000, 0x0}, uint128 = 0x403e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x403e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x403e000000000000`. `rip` was `0x7ff6d0761495` and is now `0x7ff6d076149a`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 187, line 77: `cvtss2sd xmm2, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076149a <main.main_Next+62>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb92]        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614a2     <main.main_Next+70>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fe00000, 0x0, 0x0}, v2_double = {0x3fe0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fe00000, 0x0, 0x0}, v2_int64 = {0x3fe0000000000000, 0x0}, uint128 = 0x3fe0000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It makes a double (8 bytes) from the float 0.5. The result is 0.5. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076149a` and is now `0x7ff6d07614a2`. The instruction is 8 bytes long (`f3 0f 5a 15 92 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0034`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 36 of 187, line 78: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a2 <main.main_Next+70>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x3fe0000000000000 4602678819172646912  * rip    0x7ff6d07614a7     <main.main_Next+75>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fe00000, 0x0, 0x0}, v2_double = {0x3fe0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fe00000, 0x0, 0x0}, v2_int64 = {0x3fe0000000000000, 0x0}, uint128 = 0x3fe0000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x3fe0000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3fe0000000000000`. `rip` was `0x7ff6d07614a2` and is now `0x7ff6d07614a7`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 187, line 79: `cvtss2sd xmm3, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a7 <main.main_Next+75>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb89]        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3fe0000000000000 4602678819172646912  * rip    0x7ff6d07614af     <main.main_Next+83>
  rbx 0x7ff6d087b017     140698037235735        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3febb67b, 0x0, 0x0}, v2_double = {0x3febb67b00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x7b, 0xb6, 0xeb, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3febb67b, 0x0, 0x0}, v2_int64 = {0x3febb67b00000000, 0x0}, uint128 = 0x3febb67b00000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It makes a double (8 bytes) from the float 0.8660254. The result is 0.8660254478. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d07614a7` and is now `0x7ff6d07614af`. The instruction is 8 bytes long (`f3 0f 5a 1d 89 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0038`: `d8 b3 5d 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8660254.

#### Step 38 of 187, line 80: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614af <main.main_Next+83>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3fe0000000000000 4602678819172646912  * rip    0x7ff6d07614b4     <main.main_Next+88>
  rbx 0x7ff6d087b017     140698037235735      * r9  0x3febb67b00000000 4605975683313696768    eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x403e000000000000 4629137466983448576    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x0000000000000000
0x5ffe70:    0x0000000000000000    0x3ff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3febb67b, 0x0, 0x0}, v2_double = {0x3febb67b00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x7b, 0xb6, 0xeb, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3febb67b, 0x0, 0x0}, v2_int64 = {0x3febb67b00000000, 0x0}, uint128 = 0x3febb67b00000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x3febb67b00000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x3febb67b00000000`. `rip` was `0x7ff6d07614af` and is now `0x7ff6d07614b4`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 187, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b4 <main.main_Next+88>:    call   0x7ff6d0879bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614b9     <main.main_Next+93>
  rbx 0x7ff6d087b017     140698037235735      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3a0a, 0x516d, 0x2af, 0xbf3a, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3a0a, 0x516d, 0x2af, 0xbf3a, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x516d3a0a, 0xbf3a02af, 0x0, 0x0}, v2_double = {0xbf3a02af516d3a0a, 0x0}, v16_int8 = {0xa, 0x3a, 0x6d, 0x51, 0xaf, 0x2, 0x3a, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3a0a, 0x516d, 0x2af, 0xbf3a, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x516d3a0a, 0xbf3a02af, 0x0, 0x0}, v2_int64 = {0xbf3a02af516d3a0a, 0x0}, uint128 = 0xbf3a02af516d3a0a}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x22d2, 0x845, 0x2c9, 0x3f3a, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x22d2, 0x845, 0x2c9, 0x3f3a, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x84522d2, 0x3f3a02c9, 0x0, 0x0}, v2_double = {0x3f3a02c9084522d2, 0x0}, v16_int8 = {0xd2, 0x22, 0x45, 0x8, 0xc9, 0x2, 0x3a, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x22d2, 0x845, 0x2c9, 0x3f3a, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x84522d2, 0x3f3a02c9, 0x0, 0x0}, v2_int64 = {0x3f3a02c9084522d2, 0x0}, uint128 = 0x3f3a02c9084522d2}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa797, 0x3fc2, 0xfa03, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa797, 0x3fc2, 0xfa03, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc2a797, 0x3fcffa03, 0x0, 0x0}, v2_double = {0x3fcffa033fc2a797, 0x0}, v16_int8 = {0x97, 0xa7, 0xc2, 0x3f, 0x3, 0xfa, 0xcf, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xa797, 0x3fc2, 0xfa03, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc2a797, 0x3fcffa03, 0x0, 0x0}, v2_int64 = {0x3fcffa033fc2a797, 0x0}, uint128 = 0x3fcffa033fc2a797}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x9df8, 0x4a65, 0x95e9, 0x3d68, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9df8, 0x4a65, 0x95e9, 0x3d68, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4a659df8, 0x3d6895e9, 0x0, 0x0}, v2_double = {0x3d6895e94a659df8, 0x0}, v16_int8 = {0xf8, 0x9d, 0x65, 0x4a, 0xe9, 0x95, 0x68, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x9df8, 0x4a65, 0x95e9, 0x3d68, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4a659df8, 0x3d6895e9, 0x0, 0x0}, v2_int64 = {0x3d6895e94a659df8, 0x0}, uint128 = 0x3d6895e94a659df8}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3e3e, 0xd385, 0x2ac, 0x3f3a, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3e3e, 0xd385, 0x2ac, 0x3f3a, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd3853e3e, 0x3f3a02ac, 0x0, 0x0}, v2_double = {0x3f3a02acd3853e3e, 0x0}, v16_int8 = {0x3e, 0x3e, 0x85, 0xd3, 0xac, 0x2, 0x3a, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3e3e, 0xd385, 0x2ac, 0x3f3a, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd3853e3e, 0x3f3a02ac, 0x0, 0x0}, v2_int64 = {0x3f3a02acd3853e3e, 0x0}, uint128 = 0x3f3a02acd3853e3e}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x7ff6d087b000` and is now `0x5ffdb0`. `rdx` was `0x403e000000000000` and is now `0x10000`. `r8` was `0x3fe0000000000000` and is now `0x7ffffffffffffffc`. `r9` was `0x3febb67b00000000` and is now `0x2042`. `rip` was `0x7ff6d07614b4` and is now `0x7ff6d07614b9`. The instruction is 5 bytes long (`e8 17 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 187, line 82: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b9 <main.main_Next+93>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614bd     <main.main_Next+97>
* rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x7ff6d087b017`. The processor calculates 0x7ff6d087b017 + 4 = 0x7ff6d087b01b and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6d087b017` and is now `0x7ff6d087b01b`. `rip` was `0x7ff6d07614b9` and is now `0x7ff6d07614bd`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 187, line 83: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d07614bd <main.main_Next+97>:    lea    rax,[rip+0x119b73]        # 0x7ff6d087b037 <Angles_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c4     <main.main_Next+104>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b037` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6d087b037`. `rip` was `0x7ff6d07614bd` and is now `0x7ff6d07614c4`. The instruction is 7 bytes long (`48 8d 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 187, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c4 <main.main_Next+104>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c7     <main.main_Next+107>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6d087b01b`, with `rax`, which holds `0x7ff6d087b037`. Secretly it subtracts: 0x7ff6d087b01b − 0x7ff6d087b037 = -28. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d07614c4` and is now `0x7ff6d07614c7`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 187, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c7 <main.main_Next+107>:    jb     0x7ff6d076145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145c     <main.main_Next>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d07614c7` and is now `0x7ff6d076145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b01b
0x7ff6d087b01b <Angles+8>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42340000         1110704128             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b01b
0x7ff6d087b01b <Angles+8>:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b01b`. That is the address: `0x7ff6d087b01b`. That is the place that we call `Angles+8`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x42340000`. Before, `eax` held `0xd087b037`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d087b037` and is now `0x42340000`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b01b` (`Angles+8`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42340000`.

#### Step 45 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xf0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x42340000         1110704128             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x42340000`. Before, the memory at `[Now]` held `0x41f00000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0030` were `00 00 f0 41` and are now `00 00 34 42`. The lowest byte stands first. As a number that is `0x42340000`.

#### Step 46 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b01b
0x7ff6d087b01b <Angles+8>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42340000         1110704128             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b01b
0x7ff6d087b01b <Angles+8>:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b01b`. That is the address: `0x7ff6d087b01b`. That is the place that we call `Angles+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 45. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b01b` (`Angles+8`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 47 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f667b21, 0x0, 0x0, 0x0}, v2_double = {0x3f667b21, 0x0}, v16_int8 = {0x21, 0x7b, 0x66, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f667b21, 0x0, 0x0, 0x0}, v2_int64 = {0x3f667b21, 0x0}, uint128 = 0x3f667b21}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_double = {0x3f1de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x3f1de9e7, 0x0}, uint128 = 0x3f1de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x42340000` and is now `0x0`. `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.7071068.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0034` were `00 00 00 3f` and are now `f3 04 35 3f`. The lowest byte stands first. As a float that is 0.7071068.

#### Step 49 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b01b
0x7ff6d087b01b <Angles+8>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b01b
0x7ff6d087b01b <Angles+8>:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42340000, 0x0, 0x0, 0x0}, v2_double = {0x42340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4234, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42340000, 0x0, 0x0, 0x0}, v2_int64 = {0x42340000, 0x0}, uint128 = 0x42340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b01b`. That is the address: `0x7ff6d087b01b`. That is the place that we call `Angles+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 45. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b01b` (`Angles+8`): `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 50 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 187, line 73: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076147e <main.main_Next+34>:    movss  DWORD PTR [rip+0x16ebb2],xmm0        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761486     <main.main_Next+42>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.7071068.
- **Registers:**  `rip` was `0x7ff6d076147e` and is now `0x7ff6d0761486`. The instruction is 8 bytes long (`f3 0f 11 05 b2 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0038` were `d8 b3 5d 3f` and are now `f3 04 35 3f`. The lowest byte stands first. As a float that is 0.7071068.

#### Step 52 of 187, line 74: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d0761486 <main.main_Next+42>:    lea    rcx,[rip+0x119b73]        # 0x7ff6d087b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076148d     <main.main_Next+49>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6d087b000`. `rip` was `0x7ff6d0761486` and is now `0x7ff6d076148d`. The instruction is 7 bytes long (`48 8d 0d 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 187, line 75: `cvtss2sd xmm1, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076148d <main.main_Next+49>:    cvtss2sd xmm1,DWORD PTR [rip+0x16eb9b]        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761495     <main.main_Next+57>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40468000, 0x0, 0x0}, v2_double = {0x4046800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x46, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40468000, 0x0, 0x0}, v2_int64 = {0x4046800000000000, 0x0}, uint128 = 0x4046800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It makes a double (8 bytes) from the float 45. The result is 45. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076148d` and is now `0x7ff6d0761495`. The instruction is 8 bytes long (`f3 0f 5a 0d 9b eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0030`: `00 00 34 42`. The lowest byte stands first. Reading does not change them. As a float that is 45.

#### Step 54 of 187, line 76: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d0761495 <main.main_Next+57>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076149a     <main.main_Next+62>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4046800000000000 4631530004285489152    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40468000, 0x0, 0x0}, v2_double = {0x4046800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x46, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4046, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40468000, 0x0, 0x0}, v2_int64 = {0x4046800000000000, 0x0}, uint128 = 0x4046800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4046800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4046800000000000`. `rip` was `0x7ff6d0761495` and is now `0x7ff6d076149a`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 187, line 77: `cvtss2sd xmm2, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076149a <main.main_Next+62>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb92]        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614a2     <main.main_Next+70>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4046800000000000 4631530004285489152    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It makes a double (8 bytes) from the float 0.7071068. The result is 0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076149a` and is now `0x7ff6d07614a2`. The instruction is 8 bytes long (`f3 0f 5a 15 92 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0034`: `f3 04 35 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.7071068.

#### Step 56 of 187, line 78: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a2 <main.main_Next+70>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x3fe6a09e60000000 4604544271108800512  * rip    0x7ff6d07614a7     <main.main_Next+75>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4046800000000000 4631530004285489152    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x3fe6a09e60000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3fe6a09e60000000`. `rip` was `0x7ff6d07614a2` and is now `0x7ff6d07614a7`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 187, line 79: `cvtss2sd xmm3, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a7 <main.main_Next+75>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb89]        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3fe6a09e60000000 4604544271108800512  * rip    0x7ff6d07614af     <main.main_Next+83>
  rbx 0x7ff6d087b01b     140698037235739        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4046800000000000 4631530004285489152    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It makes a double (8 bytes) from the float 0.7071068. The result is 0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d07614a7` and is now `0x7ff6d07614af`. The instruction is 8 bytes long (`f3 0f 5a 1d 89 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0038`: `f3 04 35 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.7071068.

#### Step 58 of 187, line 80: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614af <main.main_Next+83>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3fe6a09e60000000 4604544271108800512  * rip    0x7ff6d07614b4     <main.main_Next+88>
  rbx 0x7ff6d087b01b     140698037235739      * r9  0x3fe6a09e60000000 4604544271108800512    eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4046800000000000 4631530004285489152    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x403e000000000000
0x5ffe70:    0x3fe0000000000000    0x3febb67b00000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x3fe6a09e60000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x3fe6a09e60000000`. `rip` was `0x7ff6d07614af` and is now `0x7ff6d07614b4`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 187, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b4 <main.main_Next+88>:    call   0x7ff6d0879bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614b9     <main.main_Next+93>
  rbx 0x7ff6d087b01b     140698037235739      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x94e64b94, 0xbf0851b6, 0x0, 0x0}, v2_double = {0xbf0851b694e64b94, 0x0}, v16_int8 = {0x94, 0x4b, 0xe6, 0x94, 0xb6, 0x51, 0x8, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x94e64b94, 0xbf0851b6, 0x0, 0x0}, v2_int64 = {0xbf0851b694e64b94, 0x0}, uint128 = 0xbf0851b694e64b94}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa63d40e8, 0x3f0851f6, 0x0, 0x0}, v2_double = {0x3f0851f6a63d40e8, 0x0}, v16_int8 = {0xe8, 0x40, 0x3d, 0xa6, 0xf6, 0x51, 0x8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa63d40e8, 0x3f0851f6, 0x0, 0x0}, v2_int64 = {0x3f0851f6a63d40e8, 0x0}, uint128 = 0x3f0851f6a63d40e8}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd0e22222, 0x3fcfff4c, 0x0, 0x0}, v2_double = {0x3fcfff4cd0e22222, 0x0}, v16_int8 = {0x22, 0x22, 0xe2, 0xd0, 0x4c, 0xff, 0xcf, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd0e22222, 0x3fcfff4c, 0x0, 0x0}, v2_int64 = {0x3fcfff4cd0e22222, 0x0}, uint128 = 0x3fcfff4cd0e22222}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3ca2c200, 0x0, 0x0}, v2_double = {0x3ca2c20000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc2, 0xa2, 0x3c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3ca2c200, 0x0, 0x0}, v2_int64 = {0x3ca2c20000000000, 0x0}, uint128 = 0x3ca2c20000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa5a66d32, 0x3f0851a2, 0x0, 0x0}, v2_double = {0x3f0851a2a5a66d32, 0x0}, v16_int8 = {0x32, 0x6d, 0xa6, 0xa5, 0xa2, 0x51, 0x8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa5a66d32, 0x3f0851a2, 0x0, 0x0}, v2_int64 = {0x3f0851a2a5a66d32, 0x0}, uint128 = 0x3f0851a2a5a66d32}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x7ff6d087b000` and is now `0x5ffdb0`. `rdx` was `0x4046800000000000` and is now `0x10000`. `r8` was `0x3fe6a09e60000000` and is now `0x7ffffffffffffffc`. `r9` was `0x3fe6a09e60000000` and is now `0x2042`. `rip` was `0x7ff6d07614b4` and is now `0x7ff6d07614b9`. The instruction is 5 bytes long (`e8 17 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 187, line 82: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b9 <main.main_Next+93>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614bd     <main.main_Next+97>
* rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x7ff6d087b01b`. The processor calculates 0x7ff6d087b01b + 4 = 0x7ff6d087b01f and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6d087b01b` and is now `0x7ff6d087b01f`. `rip` was `0x7ff6d07614b9` and is now `0x7ff6d07614bd`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 187, line 83: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d07614bd <main.main_Next+97>:    lea    rax,[rip+0x119b73]        # 0x7ff6d087b037 <Angles_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c4     <main.main_Next+104>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b037` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6d087b037`. `rip` was `0x7ff6d07614bd` and is now `0x7ff6d07614c4`. The instruction is 7 bytes long (`48 8d 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 187, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c4 <main.main_Next+104>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c7     <main.main_Next+107>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6d087b01f`, with `rax`, which holds `0x7ff6d087b037`. Secretly it subtracts: 0x7ff6d087b01f − 0x7ff6d087b037 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d07614c4` and is now `0x7ff6d07614c7`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 187, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c7 <main.main_Next+107>:    jb     0x7ff6d076145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145c     <main.main_Next>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d07614c7` and is now `0x7ff6d076145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b01f
0x7ff6d087b01f <Angles+12>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42700000         1114636288             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b01f
0x7ff6d087b01f <Angles+12>:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b01f`. That is the address: `0x7ff6d087b01f`. That is the place that we call `Angles+12`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x42700000`. Before, `eax` held `0xd087b037`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d087b037` and is now `0x42700000`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b01f` (`Angles+12`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42700000`.

#### Step 65 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42700000         1114636288             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x42700000`. Before, the memory at `[Now]` held `0x42340000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0030` were `00 00 34 42` and are now `00 00 70 42`. The lowest byte stands first. As a number that is `0x42700000`.

#### Step 66 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b01f
0x7ff6d087b01f <Angles+12>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42700000         1114636288             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b01f
0x7ff6d087b01f <Angles+12>:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b01f`. That is the address: `0x7ff6d087b01f`. That is the place that we call `Angles+12`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b01f` (`Angles+12`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 67 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_double = {0x3f53b5d6, 0x0}, v16_int8 = {0xd6, 0xb5, 0x53, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb5d6, 0x3f53, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f53b5d6, 0x0, 0x0, 0x0}, v2_int64 = {0x3f53b5d6, 0x0}, uint128 = 0x3f53b5d6}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3f8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3f8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3f8c5e23, 0x0}, uint128 = 0x3f8c5e23}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.8660254. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x42700000` and is now `0x0`. `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_double = {0x3f5db3d8, 0x0}, v16_int8 = {0xd8, 0xb3, 0x5d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xb3d8, 0x3f5d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f5db3d8, 0x0, 0x0, 0x0}, v2_int64 = {0x3f5db3d8, 0x0}, uint128 = 0x3f5db3d8}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.8660254.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0034` were `f3 04 35 3f` and are now `d8 b3 5d 3f`. The lowest byte stands first. As a float that is 0.8660254.

#### Step 69 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b01f
0x7ff6d087b01f <Angles+12>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b01f
0x7ff6d087b01f <Angles+12>:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b01f`. That is the address: `0x7ff6d087b01f`. That is the place that we call `Angles+12`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 60. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b01f` (`Angles+12`): `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 70 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f747645, 0x0, 0x0, 0x0}, v2_double = {0x3f747645, 0x0}, v16_int8 = {0x45, 0x76, 0x74, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7645, 0x3f74, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f747645, 0x0, 0x0, 0x0}, v2_int64 = {0x3f747645, 0x0}, uint128 = 0x3f747645}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_double = {0x3e8c5e23, 0x0}, v16_int8 = {0x23, 0x5e, 0x8c, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x5e23, 0x3e8c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e8c5e23, 0x0, 0x0, 0x0}, v2_int64 = {0x3e8c5e23, 0x0}, uint128 = 0x3e8c5e23}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.5. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 187, line 73: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076147e <main.main_Next+34>:    movss  DWORD PTR [rip+0x16ebb2],xmm0        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761486     <main.main_Next+42>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f000000, 0x0, 0x0, 0x0}, v2_double = {0x3f000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f000000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f000000, 0x0}, uint128 = 0x3f000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.5.
- **Registers:**  `rip` was `0x7ff6d076147e` and is now `0x7ff6d0761486`. The instruction is 8 bytes long (`f3 0f 11 05 b2 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0038` were `f3 04 35 3f` and are now `00 00 00 3f`. The lowest byte stands first. As a float that is 0.5.

#### Step 72 of 187, line 74: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d0761486 <main.main_Next+42>:    lea    rcx,[rip+0x119b73]        # 0x7ff6d087b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076148d     <main.main_Next+49>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6d087b000`. `rip` was `0x7ff6d0761486` and is now `0x7ff6d076148d`. The instruction is 7 bytes long (`48 8d 0d 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 187, line 75: `cvtss2sd xmm1, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076148d <main.main_Next+49>:    cvtss2sd xmm1,DWORD PTR [rip+0x16eb9b]        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761495     <main.main_Next+57>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x70    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It makes a double (8 bytes) from the float 60. The result is 60. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076148d` and is now `0x7ff6d0761495`. The instruction is 8 bytes long (`f3 0f 5a 0d 9b eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0030`: `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 74 of 187, line 76: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d0761495 <main.main_Next+57>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076149a     <main.main_Next+62>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x404e000000000000 4633641066610819072    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x404e0000, 0x0, 0x0}, v2_double = {0x404e000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x4e, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x404e, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x404e0000, 0x0, 0x0}, v2_int64 = {0x404e000000000000, 0x0}, uint128 = 0x404e000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x404e000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x404e000000000000`. `rip` was `0x7ff6d0761495` and is now `0x7ff6d076149a`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 187, line 77: `cvtss2sd xmm2, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076149a <main.main_Next+62>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb92]        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614a2     <main.main_Next+70>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x404e000000000000 4633641066610819072    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xd8    0xb3    0x5d    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3febb67b, 0x0, 0x0}, v2_double = {0x3febb67b00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x7b, 0xb6, 0xeb, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3febb67b, 0x0, 0x0}, v2_int64 = {0x3febb67b00000000, 0x0}, uint128 = 0x3febb67b00000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It makes a double (8 bytes) from the float 0.8660254. The result is 0.8660254478. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076149a` and is now `0x7ff6d07614a2`. The instruction is 8 bytes long (`f3 0f 5a 15 92 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0034`: `d8 b3 5d 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.8660254.

#### Step 76 of 187, line 78: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a2 <main.main_Next+70>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x3febb67b00000000 4605975683313696768  * rip    0x7ff6d07614a7     <main.main_Next+75>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x404e000000000000 4633641066610819072    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3febb67b, 0x0, 0x0}, v2_double = {0x3febb67b00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x7b, 0xb6, 0xeb, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xb67b, 0x3feb, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3febb67b, 0x0, 0x0}, v2_int64 = {0x3febb67b00000000, 0x0}, uint128 = 0x3febb67b00000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x3febb67b00000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3febb67b00000000`. `rip` was `0x7ff6d07614a2` and is now `0x7ff6d07614a7`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 187, line 79: `cvtss2sd xmm3, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a7 <main.main_Next+75>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb89]        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3febb67b00000000 4605975683313696768  * rip    0x7ff6d07614af     <main.main_Next+83>
  rbx 0x7ff6d087b01f     140698037235743        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x404e000000000000 4633641066610819072    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fe00000, 0x0, 0x0}, v2_double = {0x3fe0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fe00000, 0x0, 0x0}, v2_int64 = {0x3fe0000000000000, 0x0}, uint128 = 0x3fe0000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It makes a double (8 bytes) from the float 0.5. The result is 0.5. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d07614a7` and is now `0x7ff6d07614af`. The instruction is 8 bytes long (`f3 0f 5a 1d 89 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0038`: `00 00 00 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.5.

#### Step 78 of 187, line 80: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614af <main.main_Next+83>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3febb67b00000000 4605975683313696768  * rip    0x7ff6d07614b4     <main.main_Next+88>
  rbx 0x7ff6d087b01f     140698037235743      * r9  0x3fe0000000000000 4602678819172646912    eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x404e000000000000 4633641066610819072    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4046800000000000
0x5ffe70:    0x3fe6a09e60000000    0x3fe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fe00000, 0x0, 0x0}, v2_double = {0x3fe0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fe0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fe00000, 0x0, 0x0}, v2_int64 = {0x3fe0000000000000, 0x0}, uint128 = 0x3fe0000000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x3fe0000000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x3fe0000000000000`. `rip` was `0x7ff6d07614af` and is now `0x7ff6d07614b4`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 187, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b4 <main.main_Next+88>:    call   0x7ff6d0879bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614b9     <main.main_Next+93>
  rbx 0x7ff6d087b01f     140698037235743      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3e25, 0xde62, 0xef3f, 0xbe03, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3e25, 0xde62, 0xef3f, 0xbe03, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde623e25, 0xbe03ef3f, 0x0, 0x0}, v2_double = {0xbe03ef3fde623e25, 0x0}, v16_int8 = {0x25, 0x3e, 0x62, 0xde, 0x3f, 0xef, 0x3, 0xbe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3e25, 0xde62, 0xef3f, 0xbe03, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde623e25, 0xbe03ef3f, 0x0, 0x0}, v2_int64 = {0xbe03ef3fde623e25, 0x0}, uint128 = 0xbe03ef3fde623e25}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fd00000, 0x0, 0x0}, v2_double = {0x3fd0000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3fd0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fd00000, 0x0, 0x0}, v2_int64 = {0x3fd0000000000000, 0x0}, uint128 = 0x3fd0000000000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3e25, 0xde62, 0xef3f, 0xbe03, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3e25, 0xde62, 0xef3f, 0xbe03, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde623e25, 0xbe03ef3f, 0x0, 0x0}, v2_double = {0xbe03ef3fde623e25, 0x0}, v16_int8 = {0x25, 0x3e, 0x62, 0xde, 0x3f, 0xef, 0x3, 0xbe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3e25, 0xde62, 0xef3f, 0xbe03, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde623e25, 0xbe03ef3f, 0x0, 0x0}, v2_int64 = {0xbe03ef3fde623e25, 0x0}, uint128 = 0xbe03ef3fde623e25}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x7ff6d087b000` and is now `0x5ffdb0`. `rdx` was `0x404e000000000000` and is now `0x10000`. `r8` was `0x3febb67b00000000` and is now `0x7ffffffffffffffc`. `r9` was `0x3fe0000000000000` and is now `0x2042`. `rip` was `0x7ff6d07614b4` and is now `0x7ff6d07614b9`. The instruction is 5 bytes long (`e8 17 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 187, line 82: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b9 <main.main_Next+93>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614bd     <main.main_Next+97>
* rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                 * eflags 0x212              [ AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x7ff6d087b01f`. The processor calculates 0x7ff6d087b01f + 4 = 0x7ff6d087b023 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6d087b01f` and is now `0x7ff6d087b023`. `rip` was `0x7ff6d07614b9` and is now `0x7ff6d07614bd`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 187, line 83: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d07614bd <main.main_Next+97>:    lea    rax,[rip+0x119b73]        # 0x7ff6d087b037 <Angles_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c4     <main.main_Next+104>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x212              [ AF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b037` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6d087b037`. `rip` was `0x7ff6d07614bd` and is now `0x7ff6d07614c4`. The instruction is 7 bytes long (`48 8d 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 187, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c4 <main.main_Next+104>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c7     <main.main_Next+107>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6d087b023`, with `rax`, which holds `0x7ff6d087b037`. Secretly it subtracts: 0x7ff6d087b023 − 0x7ff6d087b037 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d07614c4` and is now `0x7ff6d07614c7`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 187, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c7 <main.main_Next+107>:    jb     0x7ff6d076145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145c     <main.main_Next>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d07614c7` and is now `0x7ff6d076145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b023
0x7ff6d087b023 <Angles+16>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
* rax 0x42b40000         1119092736             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b023
0x7ff6d087b023 <Angles+16>:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b023`. That is the address: `0x7ff6d087b023`. That is the place that we call `Angles+16`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x42b40000`. Before, `eax` held `0xd087b037`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d087b037` and is now `0x42b40000`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b023` (`Angles+16`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a number that is `0x42b40000`.

#### Step 85 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x42b40000`. Before, the memory at `[Now]` held `0x42700000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0030` were `00 00 70 42` and are now `00 00 b4 42`. The lowest byte stands first. As a number that is `0x42b40000`.

#### Step 86 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b023
0x7ff6d087b023 <Angles+16>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x42b40000         1119092736             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b023
0x7ff6d087b023 <Angles+16>:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b023`. That is the address: `0x7ff6d087b023`. That is the place that we call `Angles+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b023` (`Angles+16`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 87 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x42b40000` and is now `0x0`. `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 88 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xd8    0xb3    0x5d    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 1.000004.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0034` were `d8 b3 5d 3f` and are now `1e 00 80 3f`. The lowest byte stands first. As a float that is 1.000004.

#### Step 89 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b023
0x7ff6d087b023 <Angles+16>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b023
0x7ff6d087b023 <Angles+16>:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b023`. That is the address: `0x7ff6d087b023`. That is the place that we call `Angles+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b023` (`Angles+16`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 90 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 187, line 73: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076147e <main.main_Next+34>:    movss  DWORD PTR [rip+0x16ebb2],xmm0        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761486     <main.main_Next+42>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is 0.
- **Registers:**  `rip` was `0x7ff6d076147e` and is now `0x7ff6d0761486`. The instruction is 8 bytes long (`f3 0f 11 05 b2 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0038` were `00 00 00 3f` and are now `00 00 00 00`. The lowest byte stands first. As a float that is 0.

#### Step 92 of 187, line 74: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d0761486 <main.main_Next+42>:    lea    rcx,[rip+0x119b73]        # 0x7ff6d087b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076148d     <main.main_Next+49>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6d087b000`. `rip` was `0x7ff6d0761486` and is now `0x7ff6d076148d`. The instruction is 7 bytes long (`48 8d 0d 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 187, line 75: `cvtss2sd xmm1, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076148d <main.main_Next+49>:    cvtss2sd xmm1,DWORD PTR [rip+0x16eb9b]        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761495     <main.main_Next+57>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xb4    0x42
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40568000, 0x0, 0x0}, v2_double = {0x4056800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x56, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40568000, 0x0, 0x0}, v2_int64 = {0x4056800000000000, 0x0}, uint128 = 0x4056800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It makes a double (8 bytes) from the float 90. The result is 90. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076148d` and is now `0x7ff6d0761495`. The instruction is 8 bytes long (`f3 0f 5a 0d 9b eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0030`: `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 94 of 187, line 76: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d0761495 <main.main_Next+57>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076149a     <main.main_Next+62>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4056800000000000 4636033603912859648    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40568000, 0x0, 0x0}, v2_double = {0x4056800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x56, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4056, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40568000, 0x0, 0x0}, v2_int64 = {0x4056800000000000, 0x0}, uint128 = 0x4056800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4056800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4056800000000000`. `rip` was `0x7ff6d0761495` and is now `0x7ff6d076149a`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 187, line 77: `cvtss2sd xmm2, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076149a <main.main_Next+62>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb92]        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614a2     <main.main_Next+70>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4056800000000000 4636033603912859648    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x1e    0x00    0x80    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_double = {0x3ff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_int64 = {0x3ff00003c0000000, 0x0}, uint128 = 0x3ff00003c0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It makes a double (8 bytes) from the float 1.000004. The result is 1.000003576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076149a` and is now `0x7ff6d07614a2`. The instruction is 8 bytes long (`f3 0f 5a 15 92 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0034`: `1e 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.000004.

#### Step 96 of 187, line 78: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a2 <main.main_Next+70>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r8  0x3ff00003c0000000 4607182434906144768  * rip    0x7ff6d07614a7     <main.main_Next+75>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4056800000000000 4636033603912859648    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_double = {0x3ff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0x3ff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0x3ff00003, 0x0, 0x0}, v2_int64 = {0x3ff00003c0000000, 0x0}, uint128 = 0x3ff00003c0000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x3ff00003c0000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3ff00003c0000000`. `rip` was `0x7ff6d07614a2` and is now `0x7ff6d07614a7`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 187, line 79: `cvtss2sd xmm3, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a7 <main.main_Next+75>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb89]        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3ff00003c0000000 4607182434906144768  * rip    0x7ff6d07614af     <main.main_Next+83>
  rbx 0x7ff6d087b023     140698037235747        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4056800000000000 4636033603912859648    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d07614a7` and is now `0x7ff6d07614af`. The instruction is 8 bytes long (`f3 0f 5a 1d 89 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0038`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 98 of 187, line 80: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614af <main.main_Next+83>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x3ff00003c0000000 4607182434906144768  * rip    0x7ff6d07614b4     <main.main_Next+88>
  rbx 0x7ff6d087b023     140698037235747      * r9  0x0                0                      eflags 0x202              [ IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4056800000000000 4636033603912859648    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x404e000000000000
0x5ffe70:    0x3febb67b00000000    0x3fe0000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0x0`. `rip` was `0x7ff6d07614af` and is now `0x7ff6d07614b4`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 187, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b4 <main.main_Next+88>:    call   0x7ff6d0879bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614b9     <main.main_Next+93>
  rbx 0x7ff6d087b023     140698037235747      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28bed2db, 0x38045e26, 0x0, 0x0}, v2_double = {0x38045e2628bed2db, 0x0}, v16_int8 = {0xdb, 0xd2, 0xbe, 0x28, 0x26, 0x5e, 0x4, 0x38, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28bed2db, 0x38045e26, 0x0, 0x0}, v2_int64 = {0x38045e2628bed2db, 0x0}, uint128 = 0x38045e2628bed2db}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x3eba0ec0, 0x0, 0x0}, v2_double = {0x3eba0ec080000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0xc0, 0xe, 0xba, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x3eba0ec0, 0x0, 0x0}, v2_int64 = {0x3eba0ec080000000, 0x0}, uint128 = 0x3eba0ec080000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x178f7163, 0xbc55acb6, 0x0, 0x0}, v2_double = {0xbc55acb6178f7163, 0x0}, v16_int8 = {0x63, 0x71, 0x8f, 0x17, 0xb6, 0xac, 0x55, 0xbc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x178f7163, 0xbc55acb6, 0x0, 0x0}, v2_int64 = {0xbc55acb6178f7163, 0x0}, uint128 = 0xbc55acb6178f7163}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1400af78, 0x37774705, 0x0, 0x0}, v2_double = {0x377747051400af78, 0x0}, v16_int8 = {0x78, 0xaf, 0x0, 0x14, 0x5, 0x47, 0x77, 0x37, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1400af78, 0x37774705, 0x0, 0x0}, v2_int64 = {0x377747051400af78, 0x0}, uint128 = 0x377747051400af78}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x7ff6d087b000` and is now `0x5ffdb0`. `rdx` was `0x4056800000000000` and is now `0x10000`. `r8` was `0x3ff00003c0000000` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x2042`. `rip` was `0x7ff6d07614b4` and is now `0x7ff6d07614b9`. The instruction is 5 bytes long (`e8 17 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 100 of 187, line 82: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b9 <main.main_Next+93>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614bd     <main.main_Next+97>
* rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x7ff6d087b023`. The processor calculates 0x7ff6d087b023 + 4 = 0x7ff6d087b027 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6d087b023` and is now `0x7ff6d087b027`. `rip` was `0x7ff6d07614b9` and is now `0x7ff6d07614bd`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 187, line 83: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d07614bd <main.main_Next+97>:    lea    rax,[rip+0x119b73]        # 0x7ff6d087b037 <Angles_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c4     <main.main_Next+104>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b037` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6d087b037`. `rip` was `0x7ff6d07614bd` and is now `0x7ff6d07614c4`. The instruction is 7 bytes long (`48 8d 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 187, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c4 <main.main_Next+104>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c7     <main.main_Next+107>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                 * eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6d087b027`, with `rax`, which holds `0x7ff6d087b037`. Secretly it subtracts: 0x7ff6d087b027 − 0x7ff6d087b037 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d07614c4` and is now `0x7ff6d07614c7`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 187, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c7 <main.main_Next+107>:    jb     0x7ff6d076145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145c     <main.main_Next>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d07614c7` and is now `0x7ff6d076145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b027
0x7ff6d087b027 <Angles+20>:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43070000         1124532224             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b027
0x7ff6d087b027 <Angles+20>:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b027`. That is the address: `0x7ff6d087b027`. That is the place that we call `Angles+20`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x43070000`. Before, `eax` held `0xd087b037`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d087b037` and is now `0x43070000`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b027` (`Angles+20`): `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43070000`.

#### Step 105 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x43070000         1124532224             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x43070000`. Before, the memory at `[Now]` held `0x42b40000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0030` were `00 00 b4 42` and are now `00 00 07 43`. The lowest byte stands first. As a number that is `0x43070000`.

#### Step 106 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b027
0x7ff6d087b027 <Angles+20>:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43070000         1124532224             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x287              [ CF PF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b027
0x7ff6d087b027 <Angles+20>:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b027`. That is the address: `0x7ff6d087b027`. That is the place that we call `Angles+20`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 135. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b027` (`Angles+20`): `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a float that is 135.

#### Step 107 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f667b21, 0x0, 0x0, 0x0}, v2_double = {0x3f667b21, 0x0}, v16_int8 = {0x21, 0x7b, 0x66, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x7b21, 0x3f66, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f667b21, 0x0, 0x0, 0x0}, v2_int64 = {0x3f667b21, 0x0}, uint128 = 0x3f667b21}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_double = {0x3f1de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x3f1d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f1de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x3f1de9e7, 0x0}, uint128 = 0x3f1de9e7}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x43070000` and is now `0x0`. `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x1e    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_double = {0x3f3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0x3f35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0x3f3504f3, 0x0}, uint128 = 0x3f3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.7071068.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0034` were `1e 00 80 3f` and are now `f3 04 35 3f`. The lowest byte stands first. As a float that is 0.7071068.

#### Step 109 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b027
0x7ff6d087b027 <Angles+20>:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b027
0x7ff6d087b027 <Angles+20>:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43070000, 0x0, 0x0, 0x0}, v2_double = {0x43070000, 0x0}, v16_int8 = {0x0, 0x0, 0x7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4307, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43070000, 0x0, 0x0, 0x0}, v2_int64 = {0x43070000, 0x0}, uint128 = 0x43070000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b027`. That is the address: `0x7ff6d087b027`. That is the place that we call `Angles+20`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 135. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b027` (`Angles+20`): `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a float that is 135.

#### Step 110 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                 * eflags 0x203              [ CF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_double = {0xbf3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0xbf3504f3, 0x0}, uint128 = 0xbf3504f3}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -0.7071068. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 111 of 187, line 73: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076147e <main.main_Next+34>:    movss  DWORD PTR [rip+0x16ebb2],xmm0        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761486     <main.main_Next+42>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0xbf
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_double = {0xbf3504f3, 0x0}, v16_int8 = {0xf3, 0x4, 0x35, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x4f3, 0xbf35, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf3504f3, 0x0, 0x0, 0x0}, v2_int64 = {0xbf3504f3, 0x0}, uint128 = 0xbf3504f3}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is -0.7071068.
- **Registers:**  `rip` was `0x7ff6d076147e` and is now `0x7ff6d0761486`. The instruction is 8 bytes long (`f3 0f 11 05 b2 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0038` were `00 00 00 00` and are now `f3 04 35 bf`. The lowest byte stands first. As a float that is -0.7071068.

#### Step 112 of 187, line 74: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d0761486 <main.main_Next+42>:    lea    rcx,[rip+0x119b73]        # 0x7ff6d087b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076148d     <main.main_Next+49>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
* rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6d087b000`. `rip` was `0x7ff6d0761486` and is now `0x7ff6d076148d`. The instruction is 7 bytes long (`48 8d 0d 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 187, line 75: `cvtss2sd xmm1, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076148d <main.main_Next+49>:    cvtss2sd xmm1,DWORD PTR [rip+0x16eb9b]        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761495     <main.main_Next+57>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x07    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x4060e000, 0x0, 0x0}, v2_double = {0x4060e00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x60, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x4060e000, 0x0, 0x0}, v2_int64 = {0x4060e00000000000, 0x0}, uint128 = 0x4060e00000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It makes a double (8 bytes) from the float 135. The result is 135. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076148d` and is now `0x7ff6d0761495`. The instruction is 8 bytes long (`f3 0f 5a 0d 9b eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0030`: `00 00 07 43`. The lowest byte stands first. Reading does not change them. As a float that is 135.

#### Step 114 of 187, line 76: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d0761495 <main.main_Next+57>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076149a     <main.main_Next+62>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
* rdx 0x4060e00000000000 4638953906796232704    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x4060e000, 0x0, 0x0}, v2_double = {0x4060e00000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xe0, 0x60, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xe000, 0x4060, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x4060e000, 0x0, 0x0}, v2_int64 = {0x4060e00000000000, 0x0}, uint128 = 0x4060e00000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4060e00000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4060e00000000000`. `rip` was `0x7ff6d0761495` and is now `0x7ff6d076149a`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 187, line 77: `cvtss2sd xmm2, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076149a <main.main_Next+62>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb92]        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614a2     <main.main_Next+70>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4060e00000000000 4638953906796232704    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It makes a double (8 bytes) from the float 0.7071068. The result is 0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076149a` and is now `0x7ff6d07614a2`. The instruction is 8 bytes long (`f3 0f 5a 15 92 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0034`: `f3 04 35 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.7071068.

#### Step 116 of 187, line 78: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a2 <main.main_Next+70>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x3fe6a09e60000000 4604544271108800512  * rip    0x7ff6d07614a7     <main.main_Next+75>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4060e00000000000 4638953906796232704    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_double = {0x3fe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0x3fe6a09e, 0x0, 0x0}, v2_int64 = {0x3fe6a09e60000000, 0x0}, uint128 = 0x3fe6a09e60000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x3fe6a09e60000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x3fe6a09e60000000`. `rip` was `0x7ff6d07614a2` and is now `0x7ff6d07614a7`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 187, line 79: `cvtss2sd xmm3, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a7 <main.main_Next+75>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb89]        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3fe6a09e60000000 4604544271108800512  * rip    0x7ff6d07614af     <main.main_Next+83>
  rbx 0x7ff6d087b027     140698037235751        r9  0x2042             8258                   eflags 0x203              [ CF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4060e00000000000 4638953906796232704    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0xbf
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_double = {0xbfe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_int64 = {0xbfe6a09e60000000, 0x0}, uint128 = 0xbfe6a09e60000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It makes a double (8 bytes) from the float -0.7071068. The result is -0.7071067691. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d07614a7` and is now `0x7ff6d07614af`. The instruction is 8 bytes long (`f3 0f 5a 1d 89 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0038`: `f3 04 35 bf`. The lowest byte stands first. Reading does not change them. As a float that is -0.7071068.

#### Step 118 of 187, line 80: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614af <main.main_Next+83>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x3fe6a09e60000000 4604544271108800512  * rip    0x7ff6d07614b4     <main.main_Next+88>
  rbx 0x7ff6d087b027     140698037235751      * r9  0xbfe6a09e60000000 -4618827765745975296   eflags 0x203              [ CF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff880           6289536                cs     0x33               51
  rdx 0x4060e00000000000 4638953906796232704    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4056800000000000
0x5ffe70:    0x3ff00003c0000000    0x0000000000000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_double = {0xbfe6a09e60000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x60, 0x9e, 0xa0, 0xe6, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x6000, 0xa09e, 0xbfe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x60000000, 0xbfe6a09e, 0x0, 0x0}, v2_int64 = {0xbfe6a09e60000000, 0x0}, uint128 = 0xbfe6a09e60000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0xbfe6a09e60000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0xbfe6a09e60000000`. `rip` was `0x7ff6d07614af` and is now `0x7ff6d07614b4`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 187, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b4 <main.main_Next+88>:    call   0x7ff6d0879bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614b9     <main.main_Next+93>
  rbx 0x7ff6d087b027     140698037235751      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864              * r10 0x5ff881           6289537                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x94e64b94, 0xbf0851b6, 0x0, 0x0}, v2_double = {0xbf0851b694e64b94, 0x0}, v16_int8 = {0x94, 0x4b, 0xe6, 0x94, 0xb6, 0x51, 0x8, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4b94, 0x94e6, 0x51b6, 0xbf08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x94e64b94, 0xbf0851b6, 0x0, 0x0}, v2_int64 = {0xbf0851b694e64b94, 0x0}, uint128 = 0xbf0851b694e64b94}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa63d40e8, 0x3f0851f6, 0x0, 0x0}, v2_double = {0x3f0851f6a63d40e8, 0x0}, v16_int8 = {0xe8, 0x40, 0x3d, 0xa6, 0xf6, 0x51, 0x8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x40e8, 0xa63d, 0x51f6, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa63d40e8, 0x3f0851f6, 0x0, 0x0}, v2_int64 = {0x3f0851f6a63d40e8, 0x0}, uint128 = 0x3f0851f6a63d40e8}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd0e22222, 0x3fcfff4c, 0x0, 0x0}, v2_double = {0x3fcfff4cd0e22222, 0x0}, v16_int8 = {0x22, 0x22, 0xe2, 0xd0, 0x4c, 0xff, 0xcf, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2222, 0xd0e2, 0xff4c, 0x3fcf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd0e22222, 0x3fcfff4c, 0x0, 0x0}, v2_int64 = {0x3fcfff4cd0e22222, 0x0}, uint128 = 0x3fcfff4cd0e22222}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3ca2c200, 0x0, 0x0}, v2_double = {0x3ca2c20000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc2, 0xa2, 0x3c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xc200, 0x3ca2, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3ca2c200, 0x0, 0x0}, v2_int64 = {0x3ca2c20000000000, 0x0}, uint128 = 0x3ca2c20000000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa5a66d32, 0x3f0851a2, 0x0, 0x0}, v2_double = {0x3f0851a2a5a66d32, 0x0}, v16_int8 = {0x32, 0x6d, 0xa6, 0xa5, 0xa2, 0x51, 0x8, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6d32, 0xa5a6, 0x51a2, 0x3f08, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa5a66d32, 0x3f0851a2, 0x0, 0x0}, v2_int64 = {0x3f0851a2a5a66d32, 0x0}, uint128 = 0x3f0851a2a5a66d32}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x18`. `rcx` was `0x7ff6d087b000` and is now `0x5ffdb0`. `rdx` was `0x4060e00000000000` and is now `0x10000`. `r8` was `0x3fe6a09e60000000` and is now `0x7ffffffffffffffc`. `r9` was `0xbfe6a09e60000000` and is now `0x2042`. `r10` was `0x5ff880` and is now `0x5ff881`. `rip` was `0x7ff6d07614b4` and is now `0x7ff6d07614b9`. The instruction is 5 bytes long (`e8 17 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 187, line 82: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b9 <main.main_Next+93>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614bd     <main.main_Next+97>
* rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x7ff6d087b027`. The processor calculates 0x7ff6d087b027 + 4 = 0x7ff6d087b02b and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6d087b027` and is now `0x7ff6d087b02b`. `rip` was `0x7ff6d07614b9` and is now `0x7ff6d07614bd`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 187, line 83: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d07614bd <main.main_Next+97>:    lea    rax,[rip+0x119b73]        # 0x7ff6d087b037 <Angles_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c4     <main.main_Next+104>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b037` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6d087b037`. `rip` was `0x7ff6d07614bd` and is now `0x7ff6d07614c4`. The instruction is 7 bytes long (`48 8d 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 187, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c4 <main.main_Next+104>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c7     <main.main_Next+107>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6d087b02b`, with `rax`, which holds `0x7ff6d087b037`. Secretly it subtracts: 0x7ff6d087b02b − 0x7ff6d087b037 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d07614c4` and is now `0x7ff6d07614c7`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 187, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c7 <main.main_Next+107>:    jb     0x7ff6d076145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145c     <main.main_Next>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d07614c7` and is now `0x7ff6d076145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b02b
0x7ff6d087b02b <Angles+24>:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43340000         1127481344             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b02b
0x7ff6d087b02b <Angles+24>:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b02b`. That is the address: `0x7ff6d087b02b`. That is the place that we call `Angles+24`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x43340000`. Before, `eax` held `0xd087b037`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d087b037` and is now `0x43340000`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b02b` (`Angles+24`): `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43340000`.

#### Step 125 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x07    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43340000         1127481344             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x43340000`. Before, the memory at `[Now]` held `0x43070000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0030` were `00 00 07 43` and are now `00 00 34 43`. The lowest byte stands first. As a number that is `0x43340000`.

#### Step 126 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b02b
0x7ff6d087b02b <Angles+24>:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43340000         1127481344             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b02b
0x7ff6d087b02b <Angles+24>:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b02b`. That is the address: `0x7ff6d087b02b`. That is the place that we call `Angles+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 180. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b02b` (`Angles+24`): `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 127 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x43340000` and is now `0x0`. `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 128 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0xf3    0x04    0x35    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is 0.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0034` were `f3 04 35 3f` and are now `00 00 00 00`. The lowest byte stands first. As a float that is 0.

#### Step 129 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b02b
0x7ff6d087b02b <Angles+24>:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b02b
0x7ff6d087b02b <Angles+24>:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43340000, 0x0, 0x0, 0x0}, v2_double = {0x43340000, 0x0}, v16_int8 = {0x0, 0x0, 0x34, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4334, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43340000, 0x0, 0x0, 0x0}, v2_int64 = {0x43340000, 0x0}, uint128 = 0x43340000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b02b`. That is the address: `0x7ff6d087b02b`. That is the place that we call `Angles+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 180. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b02b` (`Angles+24`): `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 130 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                 * eflags 0x242              [ ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 131 of 187, line 73: `movss [Across], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076147e <main.main_Next+34>:    movss  DWORD PTR [rip+0x16ebb2],xmm0        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0xf3    0x04    0x35    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761486     <main.main_Next+42>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x1e    0x00    0x80    0xbf
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Across]`. The number is -1.000004.
- **Registers:**  `rip` was `0x7ff6d076147e` and is now `0x7ff6d0761486`. The instruction is 8 bytes long (`f3 0f 11 05 b2 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0038` were `f3 04 35 bf` and are now `1e 00 80 bf`. The lowest byte stands first. As a float that is -1.000004.

#### Step 132 of 187, line 74: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6d0761486 <main.main_Next+42>:    lea    rcx,[rip+0x119b73]        # 0x7ff6d087b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076148d     <main.main_Next+49>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
* rcx 0x7ff6d087b000     140698037235712        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffdb0` and is now `0x7ff6d087b000`. `rip` was `0x7ff6d0761486` and is now `0x7ff6d076148d`. The instruction is 7 bytes long (`48 8d 0d 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 187, line 75: `cvtss2sd xmm1, [Now]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076148d <main.main_Next+49>:    cvtss2sd xmm1,DWORD PTR [rip+0x16eb9b]        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761495     <main.main_Next+57>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40668000, 0x0, 0x0}, v2_double = {0x4066800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x66, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40668000, 0x0, 0x0}, v2_int64 = {0x4066800000000000, 0x0}, uint128 = 0x4066800000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It makes a double (8 bytes) from the float 180. The result is 180. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076148d` and is now `0x7ff6d0761495`. The instruction is 8 bytes long (`f3 0f 5a 0d 9b eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0030`: `00 00 34 43`. The lowest byte stands first. Reading does not change them. As a float that is 180.

#### Step 134 of 187, line 76: `movq rdx, xmm1`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d0761495 <main.main_Next+57>:    movq   rdx,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076149a     <main.main_Next+62>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff881           6289537                cs     0x33               51
* rdx 0x4066800000000000 4640537203540230144    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40668000, 0x0, 0x0}, v2_double = {0x4066800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x66, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4066, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40668000, 0x0, 0x0}, v2_int64 = {0x4066800000000000, 0x0}, uint128 = 0x4066800000000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm1` into `rdx`: `0x4066800000000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `rdx` was `0x10000` and is now `0x4066800000000000`. `rip` was `0x7ff6d0761495` and is now `0x7ff6d076149a`. The instruction is 5 bytes long (`66 48 0f 7e ca`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 187, line 77: `cvtss2sd xmm2, [Up]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d076149a <main.main_Next+62>:    cvtss2sd xmm2,DWORD PTR [rip+0x16eb92]        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614a2     <main.main_Next+70>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4066800000000000 4640537203540230144    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d076149a` and is now `0x7ff6d07614a2`. The instruction is 8 bytes long (`f3 0f 5a 15 92 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0034`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 136 of 187, line 78: `movq r8, xmm2`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a2 <main.main_Next+70>:    movq   r8,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6d07614a7     <main.main_Next+75>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4066800000000000 4640537203540230144    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It copies 8 bytes, only the bits, from `xmm2` into `r8`: `0x0`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x0`. `rip` was `0x7ff6d07614a2` and is now `0x7ff6d07614a7`. The instruction is 5 bytes long (`66 49 0f 7e d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 187, line 79: `cvtss2sd xmm3, [Across]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x7ff6d07614a7 <main.main_Next+75>:    cvtss2sd xmm3,DWORD PTR [rip+0x16eb89]        # 0x7ff6d08d0038 <Across>
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x1e    0x00    0x80    0xbf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6d07614af     <main.main_Next+83>
  rbx 0x7ff6d087b02b     140698037235755        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4066800000000000 4640537203540230144    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0038
0x7ff6d08d0038 <Across>:    0x1e    0x00    0x80    0xbf
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_double = {0xbff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_int64 = {0xbff00003c0000000, 0x0}, uint128 = 0xbff00003c0000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0038`. It makes a double (8 bytes) from the float -1.000004. The result is -1.000003576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x7ff6d07614a7` and is now `0x7ff6d07614af`. The instruction is 8 bytes long (`f3 0f 5a 1d 89 eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d08d0038`: `1e 00 80 bf`. The lowest byte stands first. Reading does not change them. As a float that is -1.000004.

#### Step 138 of 187, line 80: `movq r9, xmm3`

*the copy for printf*

```text
(gdb) x/i $rip
=> 0x7ff6d07614af <main.main_Next+83>:    movq   r9,xmm3
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6d07614b4     <main.main_Next+88>
  rbx 0x7ff6d087b02b     140698037235755      * r9  0xbff00003c0000000 -4616189601948631040   eflags 0x242              [ ZF IF ]
  rcx 0x7ff6d087b000     140698037235712        r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x4066800000000000 4640537203540230144    r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4060e00000000000
0x5ffe70:    0x3fe6a09e60000000    0xbfe6a09e60000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_double = {0xbff00003c0000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc0, 0x3, 0x0, 0xf0, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc000, 0x3, 0xbff0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc0000000, 0xbff00003, 0x0, 0x0}, v2_int64 = {0xbff00003c0000000, 0x0}, uint128 = 0xbff00003c0000000}
```

- **What:** It copies 8 bytes, only the bits, from `xmm3` into `r9`: `0xbff00003c0000000`. Nothing is converted. `printf` on Windows wants the bits of a double in a normal register too, that is why we often see this step.
- **Registers:**  `r9` was `0x2042` and is now `0xbff00003c0000000`. `rip` was `0x7ff6d07614af` and is now `0x7ff6d07614b4`. The instruction is 5 bytes long (`66 49 0f 7e d9`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 187, line 81: `call printf`

*show the line*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b4 <main.main_Next+88>:    call   0x7ff6d0879bd0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614b9     <main.main_Next+93>
  rbx 0x7ff6d087b02b     140698037235755      * r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x7903, 0xa6d7, 0x6dd0, 0xbd88, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7903, 0xa6d7, 0x6dd0, 0xbd88, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa6d77903, 0xbd886dd0, 0x0, 0x0}, v2_double = {0xbd886dd0a6d77903, 0x0}, v16_int8 = {0x3, 0x79, 0xd7, 0xa6, 0xd0, 0x6d, 0x88, 0xbd, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7903, 0xa6d7, 0x6dd0, 0xbd88, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa6d77903, 0xbd886dd0, 0x0, 0x0}, v2_int64 = {0xbd886dd0a6d77903, 0x0}, uint128 = 0xbd886dd0a6d77903}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x28bed2db, 0x38045e26, 0x0, 0x0}, v2_double = {0x38045e2628bed2db, 0x0}, v16_int8 = {0xdb, 0xd2, 0xbe, 0x28, 0x26, 0x5e, 0x4, 0x38, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xd2db, 0x28be, 0x5e26, 0x3804, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x28bed2db, 0x38045e26, 0x0, 0x0}, v2_int64 = {0x38045e2628bed2db, 0x0}, uint128 = 0x38045e2628bed2db}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x3eba0ec0, 0x0, 0x0}, v2_double = {0x3eba0ec080000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0xc0, 0xe, 0xba, 0x3e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x8000, 0xec0, 0x3eba, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x3eba0ec0, 0x0, 0x0}, v2_int64 = {0x3eba0ec080000000, 0x0}, uint128 = 0x3eba0ec080000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x178f7163, 0xbc55acb6, 0x0, 0x0}, v2_double = {0xbc55acb6178f7163, 0x0}, v16_int8 = {0x63, 0x71, 0x8f, 0x17, 0xb6, 0xac, 0x55, 0xbc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7163, 0x178f, 0xacb6, 0xbc55, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x178f7163, 0xbc55acb6, 0x0, 0x0}, v2_int64 = {0xbc55acb6178f7163, 0x0}, uint128 = 0xbc55acb6178f7163}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1400af78, 0x37774705, 0x0, 0x0}, v2_double = {0x377747051400af78, 0x0}, v16_int8 = {0x78, 0xaf, 0x0, 0x14, 0x5, 0x47, 0x77, 0x37, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xaf78, 0x1400, 0x4705, 0x3777, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1400af78, 0x37774705, 0x0, 0x0}, v2_int64 = {0x377747051400af78, 0x0}, uint128 = 0x377747051400af78}
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x18`. `rcx` was `0x7ff6d087b000` and is now `0x5ffdb0`. `rdx` was `0x4066800000000000` and is now `0x10000`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0xbff00003c0000000` and is now `0x2042`. `rip` was `0x7ff6d07614b4` and is now `0x7ff6d07614b9`. The instruction is 5 bytes long (`e8 17 87 11 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 140 of 187, line 82: `add rbx, 4`

*go to the next angle*

```text
(gdb) x/i $rip
=> 0x7ff6d07614b9 <main.main_Next+93>:    add    rbx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614bd     <main.main_Next+97>
* rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `rbx` held `0x7ff6d087b02b`. The processor calculates 0x7ff6d087b02b + 4 = 0x7ff6d087b02f and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x7ff6d087b02b` and is now `0x7ff6d087b02f`. `rip` was `0x7ff6d07614b9` and is now `0x7ff6d07614bd`. The instruction is 4 bytes long (`48 83 c3 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 187, line 83: `lea rax, [Angles_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x7ff6d07614bd <main.main_Next+97>:    lea    rax,[rip+0x119b73]        # 0x7ff6d087b037 <Angles_End>
(gdb) stepi
(gdb) info registers
* rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c4     <main.main_Next+104>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d087b037` goes into `rax`. This is the address of `Angles+36`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff6d087b037`. `rip` was `0x7ff6d07614bd` and is now `0x7ff6d07614c4`. The instruction is 7 bytes long (`48 8d 05 73 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 187, line 84: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c4 <main.main_Next+104>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d07614c7     <main.main_Next+107>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                 * eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** `cmp` compares `rbx`, which holds `0x7ff6d087b02f`, with `rax`, which holds `0x7ff6d087b037`. Secretly it subtracts: 0x7ff6d087b02f − 0x7ff6d087b037 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6d07614c4` and is now `0x7ff6d07614c7`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 187, line 85: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6d07614c7 <main.main_Next+107>:    jb     0x7ff6d076145c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d087b037     140698037235767        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145c     <main.main_Next>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6d07614c7` and is now `0x7ff6d076145c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 187, line 66: `mov eax, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d076145c <main.main_Next>:    mov    eax,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b02f
0x7ff6d087b02f <Angles+28>:    0x00    0x00    0x87    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43870000         1132920832             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076145e     <main.main_Next+2>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b02f
0x7ff6d087b02f <Angles+28>:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b02f`. That is the address: `0x7ff6d087b02f`. That is the place that we call `Angles+28`. It copies 4 bytes from the memory at `[rbx]` into `eax`. The number is `0x43870000`. Before, `eax` held `0xd087b037`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff6d087b037` and is now `0x43870000`. `rip` was `0x7ff6d076145c` and is now `0x7ff6d076145e`. The instruction is 2 bytes long (`8b 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b02f` (`Angles+28`): `00 00 87 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43870000`.

#### Step 145 of 187, line 67: `mov [Now], eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076145e <main.main_Next+2>:    mov    DWORD PTR [rip+0x16ebcc],eax        # 0x7ff6d08d0030 <Now>
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x34    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43870000         1132920832             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761464     <main.main_Next+8>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0030
0x7ff6d08d0030 <Now>:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0030`. It copies 4 bytes from `eax` into the memory at `[Now]`. The number is `0x43870000`. Before, the memory at `[Now]` held `0x43340000`. That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff6d076145e` and is now `0x7ff6d0761464`. The instruction is 6 bytes long (`89 05 cc eb 16 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0030` were `00 00 34 43` and are now `00 00 87 43`. The lowest byte stands first. As a number that is `0x43870000`.

#### Step 146 of 187, line 68: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761464 <main.main_Next+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b02f
0x7ff6d087b02f <Angles+28>:    0x00    0x00    0x87    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43870000         1132920832             r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761468     <main.main_Next+12>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x283              [ CF SF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b02f
0x7ff6d087b02f <Angles+28>:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43870000, 0x0, 0x0, 0x0}, v2_double = {0x43870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43870000, 0x0, 0x0, 0x0}, v2_int64 = {0x43870000, 0x0}, uint128 = 0x43870000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b02f`. That is the address: `0x7ff6d087b02f`. That is the place that we call `Angles+28`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 270. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761464` and is now `0x7ff6d0761468`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b02f` (`Angles+28`): `00 00 87 43`. The lowest byte stands first. Reading does not change them. As a float that is 270.

#### Step 147 of 187, line 69: `call Sine`

*its sine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761468 <main.main_Next+12>:    call   0x7ff6d076163a <Sine>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076146d     <main.main_Next+17>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                 * eflags 0x242              [ ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x401de9e7, 0x0, 0x0, 0x0}, v2_double = {0x401de9e7, 0x0}, v16_int8 = {0xe7, 0xe9, 0x1d, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xe9e7, 0x401d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x401de9e7, 0x0, 0x0, 0x0}, v2_int64 = {0x401de9e7, 0x0}, uint128 = 0x401de9e7}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Sine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: -1.000004. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x43870000` and is now `0x1`. `rip` was `0x7ff6d0761468` and is now `0x7ff6d076146d`. The instruction is 5 bytes long (`e8 cd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 148 of 187, line 70: `movss [Up], xmm0`

*keep it*

```text
(gdb) x/i $rip
=> 0x7ff6d076146d <main.main_Next+17>:    movss  DWORD PTR [rip+0x16ebbf],xmm0        # 0x7ff6d08d0034 <Up>
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761475     <main.main_Next+25>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d08d0034
0x7ff6d08d0034 <Up>:    0x1e    0x00    0x80    0xbf
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf80001e, 0x0, 0x0, 0x0}, v2_double = {0xbf80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf80001e, 0x0, 0x0, 0x0}, v2_int64 = {0xbf80001e, 0x0}, uint128 = 0xbf80001e}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d08d0034`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Up]`. The number is -1.000004.
- **Registers:**  `rip` was `0x7ff6d076146d` and is now `0x7ff6d0761475`. The instruction is 8 bytes long (`f3 0f 11 05 bf eb 16 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d08d0034` were `00 00 00 00` and are now `1e 00 80 bf`. The lowest byte stands first. As a float that is -1.000004.

#### Step 149 of 187, line 71: `movss xmm0, [rbx]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d0761475 <main.main_Next+25>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x7ff6d087b02f
0x7ff6d087b02f <Angles+28>:    0x00    0x00    0x87    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d0761479     <main.main_Next+29>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                   eflags 0x242              [ ZF IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff6d087b02f
0x7ff6d087b02f <Angles+28>:    0x00    0x00    0x87    0x43
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43870000, 0x0, 0x0, 0x0}, v2_double = {0x43870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4387, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43870000, 0x0, 0x0, 0x0}, v2_int64 = {0x43870000, 0x0}, uint128 = 0x43870000}
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6d087b02f`. That is the address: `0x7ff6d087b02f`. That is the place that we call `Angles+28`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 270. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d0761475` and is now `0x7ff6d0761479`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d087b02f` (`Angles+28`): `00 00 87 43`. The lowest byte stands first. Reading does not change them. As a float that is 270.

#### Step 150 of 187, line 72: `call Cosine`

*its cosine*

```text
(gdb) x/i $rip
=> 0x7ff6d0761479 <main.main_Next+29>:    call   0x7ff6d0761630 <Cosine>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d076147e     <main.main_Next+34>
  rbx 0x7ff6d087b02f     140698037235759        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffdb0           6290864                r10 0x5ff881           6289537                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffcb0           6290608                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7a8a50           8030800                es     0x2b               43
  rbp 0x7ff6d0af34b8     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7a85e0           8029664                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x4066800000000000
0x5ffe70:    0x0000000000000000    0xbff00003c0000000
0x5ffe80:    0x00007ff6d0af34b0    0x00007ff6d07610c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/55xb 0x7ff6d087b000
0x7ff6d087b000 <__data_start__>:    0x25    0x35    0x2e    0x30    0x66    0x20    0x25    0x38
0x7ff6d087b008 <__data_start__+8>:    0x2e    0x34    0x66    0x20    0x25    0x38    0x2e    0x34
0x7ff6d087b010 <__data_start__+16>:    0x66    0x0a    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d087b018 <Angles+5>:    0x00    0xf0    0x41    0x00    0x00    0x34    0x42    0x00
0x7ff6d087b020 <Angles+13>:    0x00    0x70    0x42    0x00    0x00    0xb4    0x42    0x00
0x7ff6d087b028 <Angles+21>:    0x00    0x07    0x43    0x00    0x00    0x34    0x43    0x00
0x7ff6d087b030 <Angles+29>:    0x00    0x87    0x43    0x00    0x00    0xb4    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Cosine`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `xmm0` holds what the function gives back, because the answer is a number with a point: 0. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d0761479` and is now `0x7ff6d076147e`. The instruction is 5 bytes long (`e8 b2 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 20 to 150 of the 187 steps of `table`.** You find all of them in the extra book [51-angles.pdf](../textbook/steps/51-angles.pdf).

---

## More Programs

The extra book [51-angles.pdf](../textbook/steps/51-angles.pdf) shows the steps of the other programs of this chapter, too: `broken` (52), `fixed` (50), `hand` (65), `radar` (103), `spiral` (74), `walker` (124).

[Back to Week 73](WEEK073.md)
