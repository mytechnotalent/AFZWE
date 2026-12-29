# Week 58a: Every Line and Every Step in GDB

This is the second notebook of [Week 58](WEEK058.md), *Sorting: Quicksort, the Race and Binary Search*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 57a](../WEEK057/WEEK057a.md) has stopped. There you also find the source code of `insertion`, and the way into `gdb`.

#### Step 91 of 405, line 114: `call Show_List`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414dd <main.main_Next+27>:    call   0x7ff6bf341450 <Show_List.Show_List_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341450     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6bf3414e2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_List`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6bf3414dd` and is now `0x7ff6bf341450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `e2 14 34 bf f6 7f 00 00`. As a number that is `0x7ff6bf3414e2`.

#### Step 92 of 405, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341450 <Show_List.Show_List_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341451     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff6bf347040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff6bf341450` and is now `0x7ff6bf341451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 34 bf f6 7f 00 00`. As a number that is `0x7ff6bf347040`.

#### Step 93 of 405, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341451 <Show_List.Show_List_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341453     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff6bf347040
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff6bf341451` and is now `0x7ff6bf341453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 94 of 405, line 48: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341453 <Show_List.Show_List_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341455     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x287              [ CF PF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 6741888 (in hex `0x66df80`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff6bf341453` and is now `0x7ff6bf341455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `80 df 66 00 00 00 00 00`. As a number that is 6741888 (in hex `0x66df80`).

#### Step 95 of 405, line 49: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341455 <Show_List.Show_List_Push_Registers+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341459     <Show_List.Show_Lis…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff6bf341455` and is now `0x7ff6bf341459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 96 of 405, line 50: `mov rbx, rcx`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff6bf341459 <Show_List.Show_List_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34145c     <Show_List.Show_Lis…
* rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff6bf343004`. Before, `rbx` held `0x7ff6bf347040`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff6bf347040` and is now `0x7ff6bf343004`. `rip` was `0x7ff6bf341459` and is now `0x7ff6bf34145c`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 405, line 51: `mov r12d, edx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf34145c <Show_List.Show_List_Push_Registers+12>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34145f     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                    * r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `6`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x6`. `rip` was `0x7ff6bf34145c` and is now `0x7ff6bf34145f`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 405, line 52: `mov r13d, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff6bf34145f <Show_List.Show_List_Push_Registers+15>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `0x66df80`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x66df80` and is now `0x0`. `rip` was `0x7ff6bf34145f` and is now `0x7ff6bf341465`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x2                2                      cs     0x33               51
  rdx 0x6                6                      r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x7ff6bf343004` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x50               80                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x2                2                      cs     0x33               51
* rdx 0x14               20                     r11 0x32               50                     ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343004
0x7ff6bf343004 <Numbers>:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `0`. It calculates `rbx+r13*4` and gets `0x7ff6bf343004`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 20 (in hex `0x14`). Before, `edx` held `6`. That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6` and is now `0x14`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343004` (`Numbers`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 101 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x50` and is now `0x3`. `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x14` and is now `0x10000`. `r9` was `0x1` and is now `0x2042`. `r10` was `0x2` and is now `0x5ffa3e`. `r11` was `0x32` and is now `0x5ffc70`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 102 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with `r12d`, which holds `6`. Secretly it subtracts: 1 − 6 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x32               50                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000001
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343008
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `1`. It calculates `rbx+r13*4` and gets `0x7ff6bf343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 50 (in hex `0x32`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x32`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343008` (`Numbers+4`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 107 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x32` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with `r12d`, which holds `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x50               80                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf34300c
0x7ff6bf34300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `2`. It calculates `rbx+r13*4` and gets `0x7ff6bf34300c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 80 (in hex `0x50`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x50`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf34300c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 113 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x50` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 114 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `3`, with `r12d`, which holds `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343010
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0xa                10                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343010
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `3`. It calculates `rbx+r13*4` and gets `0x7ff6bf343010`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xa`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343010` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 119 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0xa` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 120 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `4`, with `r12d`, which holds `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343014
0x7ff6bf343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x3c               60                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343014
0x7ff6bf343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `4`. It calculates `rbx+r13*4` and gets `0x7ff6bf343014`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 60 (in hex `0x3c`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3c`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343014` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 125 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x3c` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 126 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r13` was `0x4` and is now `0x5`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `5`, with `r12d`, which holds `6`. Secretly it subtracts: 5 − 6 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341465     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 405, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff6bf343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34146c     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff6bf343000`. `rip` was `0x7ff6bf341465` and is now `0x7ff6bf34146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 405, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff6bf34146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff6bf343018
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341470     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff6bf343000     140697746550784        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x1e               30                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/4xb 0x7ff6bf343018
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff6bf343004` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x7ff6bf343018`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1e`. `rip` was `0x7ff6bf34146c` and is now `0x7ff6bf341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343018` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 131 of 405, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6bf341470 <Show_List.Show_List_Next+11>:    call   0x7ff6bf342640 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341475     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6bf343000` and is now `0x5ffd70`. `rdx` was `0x1e` and is now `0x10000`. `rip` was `0x7ff6bf341470` and is now `0x7ff6bf341475`. The instruction is 5 bytes long (`e8 cb 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 132 of 405, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff6bf341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341478     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r13` was `0x5` and is now `0x6`. `rip` was `0x7ff6bf341475` and is now `0x7ff6bf341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 405, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `6`, with `r12d`, which holds `6`. Secretly it subtracts: 6 − 6 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341478` and is now `0x7ff6bf34147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 405, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147b <Show_List.Show_List_Next+22>:    jl     0x7ff6bf341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34147d     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6bf34147b` and is now `0x7ff6bf34147d`. The instruction is 2 bytes long (`7c e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 405, line 60: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff6bf34147d <Show_List.Show_List_Next+24>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341482     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0xa`. `rip` was `0x7ff6bf34147d` and is now `0x7ff6bf341482`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 405, line 61: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff6bf341482 <Show_List.Show_List_Next+29>:    call   0x7ff6bf3427d0 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341487     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788      * r9  0x1                1                    * eflags 0x202              [ IF ]
* rcx 0x5ffdd0           6290896              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffdd0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ffa3e` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff6bf341482` and is now `0x7ff6bf341487`. The instruction is 5 bytes long (`e8 49 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 137 of 405, line 63: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf341487 <Show_List.Show_List_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34148b     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000066df80    0x0000000000000001
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff6bf341487` and is now `0x7ff6bf34148b`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 138 of 405, line 64: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf34148b <Show_List.Show_List_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34148d     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x42               66                   * r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff6bf347040
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 6741888 (in hex `0x66df80`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `r13` was `0x6` and is now `0x66df80`. `rip` was `0x7ff6bf34148b` and is now `0x7ff6bf34148d`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `80 df 66 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 139 of 405, line 65: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf34148d <Show_List.Show_List_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34148f     <Show_List.Show_Lis…
  rbx 0x7ff6bf343004     140697746550788        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6bf347040    0x00007ff6bf3414e2
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x6` and is now `0x1`. `rip` was `0x7ff6bf34148d` and is now `0x7ff6bf34148f`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 140 of 405, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff6bf34148f <Show_List.Show_List_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341490     <Show_List.Show_Lis…
* rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414e2    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff6bf347040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff6bf343004` and is now `0x7ff6bf347040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff6bf34148f` and is now `0x7ff6bf341490`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 34 bf f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 141 of 405, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff6bf341490 <Show_List.Show_List_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414e2     <main.main_Next+32>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x2                2                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6bf3414e2`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff6bf341490` and is now `0x7ff6bf3414e2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `e2 14 34 bf f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 142 of 405, line 115: `inc r14d`

*go to the next card*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414e2 <main.main_Next+32>:    inc    r14d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414e5     <main.main_Next+35>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s… * r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r14d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r14` was `0x2` and is now `0x3`. `rip` was `0x7ff6bf3414e2` and is now `0x7ff6bf3414e5`. The instruction is 3 bytes long (`41 ff c6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 405, line 116: `cmp r14d, 6`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414e5 <main.main_Next+35>:    cmp    r14d,0x6
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414e9     <main.main_Next+39>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                    * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r14d`, which holds `3`, with the number `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf3414e5` and is now `0x7ff6bf3414e9`. The instruction is 4 bytes long (`41 83 fe 06`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 405, line 117: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414e9 <main.main_Next+39>:    jl     0x7ff6bf3414c2 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414c2     <main.main_Next>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff6bf3414e9` and is now `0x7ff6bf3414c2`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 145 of 405, line 109: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414c2 <main.main_Next>:    lea    rcx,[rip+0x1b3b]        # 0x7ff6bf343004 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414c9     <main.main_Next+7>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff6bf343004     140697746550788        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6bf343004` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x5ffdd0` and is now `0x7ff6bf343004`. `rip` was `0x7ff6bf3414c2` and is now `0x7ff6bf3414c9`. The instruction is 7 bytes long (`48 8d 0d 3b 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 405, line 110: `mov edx, r14d`

*load the number of the card*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414c9 <main.main_Next+7>:    mov    edx,r14d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf3414cc     <main.main_Next+10>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
* rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6bf347040
0x5ffe80:    0x0000000000000000    0x00007ff6bf3410c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r14d` into `edx`. The number is `3`. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `r14d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3`. `rip` was `0x7ff6bf3414c9` and is now `0x7ff6bf3414cc`. The instruction is 3 bytes long (`44 89 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 405, line 111: `call Put_In`

*put it at its place*

```text
(gdb) x/i $rip
=> 0x7ff6bf3414cc <main.main_Next+10>:    call   0x7ff6bf341491 <Put_In.Put_In_Start>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341491     <Put_In.Put_In_Star…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff6bf3414d1`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put_In`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff6bf3414cc` and is now `0x7ff6bf341491`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `d1 14 34 bf f6 7f 00 00`. As a number that is `0x7ff6bf3414d1`.

#### Step 148 of 405, line 80: `mov r10d, edx`

*begin at its own place*

```text
(gdb) x/i $rip
=> 0x7ff6bf341491 <Put_In.Put_In_Start>:    mov    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341494     <Put_In.Put_In_Star…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788      * r10 0x3                3                      cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r10d`. The number is `3`. Before, `r10d` held `0x15fe9e80`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ffd15fe9e80` and is now `0x3`. `rip` was `0x7ff6bf341491` and is now `0x7ff6bf341494`. The instruction is 3 bytes long (`41 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 405, line 81: `mov eax, [rcx+r10*4]`

*take the number out*

```text
(gdb) x/i $rip
=> 0x7ff6bf341494 <Put_In.Put_In_Start+3>:    mov    eax,DWORD PTR [rcx+r10*4]
(gdb) x/4xb 0x7ff6bf343010
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf341498     <Put_In.Put_In_Look>
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x3                3                      cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/4xb 0x7ff6bf343010
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff6bf343004` and `r10` holds `3`. It calculates `rcx+r10*4` and gets `0x7ff6bf343010`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rcx+r10*4]` into `eax`. The number is 10 (in hex `0xa`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rcx+r10*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff6bf341494` and is now `0x7ff6bf341498`. The instruction is 4 bytes long (`42 8b 04 91`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6bf343010` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 150 of 405, line 83: `cmp r10d, 0`

*is this the front?*

```text
(gdb) x/i $rip
=> 0x7ff6bf341498 <Put_In.Put_In_Look>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6bf34149c     <Put_In.Put_In_Look…
  rbx 0x7ff6bf347040     140697746567232        r9  0x1                1                    * eflags 0x206              [ PF IF ]
  rcx 0x7ff6bf343004     140697746550788        r10 0x3                3                      cs     0x33               51
  rdx 0x3                3                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x42               66                     r13 0x66df80           6741888                es     0x2b               43
  rbp 0x7ff6bf347048     <__native_startup_s…   r14 0x3                3                      fs     0x53               83
  rsp 0x5ffe58           0x5ffe58               r15 0x66def0           6741744                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff6bf3414d1    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff6bf347040    0x0000000000000000
0x5ffe88:    0x00007ff6bf3410c9    0x00007ff600000002
(gdb) x/28xb 0x7ff6bf343000
0x7ff6bf343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff6bf343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff6bf343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff6bf343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with the number `0`. Secretly it subtracts: 3 − 0 = 3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff6bf341498` and is now `0x7ff6bf34149c`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `quick.asm`: the source code

```nasm
;
; FILE: quick.asm
;
; DESCRIPTION:
; Sorts by splitting the list again and again.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%d ", 0                                            ; one number
Numbers:
  dd        50, 20, 80, 10, 60, 30                              ; six numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows all numbers of a list in one line.
;
; @details It ends the line, too.
;
; @param   rcx  address of the list
; @param   edx  how many numbers
; @retval  None
;
Show_List:
.Show_List_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep the address
  mov       r12d, edx                                           ; keep the count
  mov       r13d, 0                                             ; begin with number 0
.Show_List_Next:
  lea       rcx, [Form]                                         ; load address of the line
  mov       edx, [rbx+r13*4]                                    ; load one number
  call      printf                                              ; show it
  inc       r13d                                                ; go to the next one
  cmp       r13d, r12d                                          ; compare with the count
  jl        .Show_List_Next                                     ; repeat for all
  mov       ecx, 10                                             ; load the letter
  call      putchar                                             ; end the line
.Show_List_Pop_Registers:
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts a part of a list.
;
; @details Small numbers go to the left, then both sides are sorted alone.
;
; @param   rcx  address of the list
; @param   edx  first index
; @param   r8d  last index
; @retval  None
;
Quick_Sort:
.Quick_Sort_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  mov       rbx, rcx                                            ; keep address of the list
  mov       r12d, edx                                           ; keep the first index
  mov       r13d, r8d                                           ; keep the last index
  cmp       r12d, r13d                                          ; is there only one number?
  jge       .Quick_Sort_Pop_Registers                           ; yes, it is sorted
.Quick_Sort_Split:
  mov       eax, [rbx+r13*4]                                    ; the last number is the judge
  mov       r10d, r12d                                          ; the next small one goes here
  mov       r11d, r12d                                          ; begin with the first number
.Quick_Sort_Look:
  mov       r9d, [rbx+r11*4]                                    ; load one number
  cmp       r9d, eax                                            ; is it smaller than the judge?
  jge       .Quick_Sort_Skip                                    ; no, it may stay
  mov       r8d, [rbx+r10*4]                                    ; load the one in front
  mov       [rbx+r10*4], r9d                                    ; put the small one there
  mov       [rbx+r11*4], r8d                                    ; put the other one here
  inc       r10d                                                ; one small number more
.Quick_Sort_Skip:
  inc       r11d                                                ; go to the next number
  cmp       r11d, r13d                                          ; compare with the last index
  jl        .Quick_Sort_Look                                    ; repeat for all
  mov       r8d, [rbx+r10*4]                                    ; load the first large one
  mov       [rbx+r10*4], eax                                    ; the judge goes between both
  mov       [rbx+r13*4], r8d                                    ; the large one goes to the end
.Quick_Sort_Sides:
  mov       r14d, r10d                                          ; keep the place of the judge
  mov       rcx, rbx                                            ; load address of the list
  mov       edx, r12d                                           ; load the first index
  lea       r8d, [r14-1]                                        ; it ends before the judge
  call      Quick_Sort                                          ; sort the left side
  mov       rcx, rbx                                            ; load address of the list
  lea       edx, [r14+1]                                        ; it begins behind the judge
  mov       r8d, r13d                                           ; load the last index
  call      Quick_Sort                                          ; sort the right side
.Quick_Sort_Pop_Registers:
  add       rsp, 40                                             ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Sorts six numbers.
;
; @details The function calls itself for both sides.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 40                                             ; reserve space on the stack
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 0                                              ; first index
  mov       r8d, 5                                              ; last index
  call      Quick_Sort                                          ; sort everything
  lea       rcx, [Numbers]                                      ; load address of the list
  mov       edx, 6                                              ; load the count
  call      Show_List                                           ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                        | **What it does**                                             |
| -------- | ------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                   | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                 | `printf` is not in this file. The linker finds it in a library. |
| 15       | `extern putchar`                | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `Form:`                         | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 25       | `db "%d ", 0`                   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 26       | `Numbers:`                      | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 27       | `dd 50, 20, 80, 10, 60, 30`     | It writes 6 numbers into memory. `dd` means 4 bytes for each number. |
| 33       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `Show_List:`                    | The function `Show_List` begins here. What it does: Shows all numbers of a list in one line. |
| 45       | `.Show_List_Push_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Push_Registers`. |
| 46       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r13`                      | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `sub rsp, 32`                   | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov rbx, rcx`                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 51       | `mov r12d, edx`                 | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 52       | `mov r13d, 0`                   | It puts the number 0 into `r13d`. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 53       | `.Show_List_Next:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Next`. |
| 54       | `lea rcx, [Form]`               | It works out the address of `Form` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `mov edx, [rbx+r13*4]`          | It goes to the memory at the address in `rbx` plus `r13` times 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 56       | `call printf`                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 57       | `inc r13d`                      | It adds 1 to `r13d` (4 bytes). Writing to `r13d` sets the upper half of `r13` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 58       | `cmp r13d, r12d`                | It compares the number in `r13d` (4 bytes) with the number in `r12d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 59       | `jl .Show_List_Next`            | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Show_List_Next`. If no, it simply goes on with the next line. |
| 60       | `mov ecx, 10`                   | It puts the number 10 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 61       | `call putchar`                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. |
| 62       | `.Show_List_Pop_Registers:`     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_List_Pop_Registers`. |
| 63       | `add rsp, 32`                   | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 64       | `pop r13`                       | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 65       | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 67       | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `Quick_Sort:`                   | The function `Quick_Sort` begins here. What it does: Sorts a part of a list. |
| 80       | `.Quick_Sort_Push_Registers:`   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Push_Registers`. |
| 81       | `push rbx`                      | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `push r12`                      | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 83       | `push r13`                      | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `push r14`                      | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 85       | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 86       | `mov rbx, rcx`                  | It copies the number in `rcx` into `rbx`. `rcx` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 87       | `mov r12d, edx`                 | It copies the number in `edx` into `r12d`. `edx` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 88       | `mov r13d, r8d`                 | It copies the number in `r8d` into `r13d`. `r8d` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 89       | `cmp r12d, r13d`                | It compares the number in `r12d` (4 bytes) with the number in `r13d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 90       | `jge .Quick_Sort_Pop_Registers` | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Quick_Sort_Pop_Registers`. If no, it simply goes on with the next line. |
| 91       | `.Quick_Sort_Split:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Split`. |
| 92       | `mov eax, [rbx+r13*4]`          | It goes to the memory at the address in `rbx` plus `r13` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 93       | `mov r10d, r12d`                | It copies the number in `r12d` into `r10d`. `r12d` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 94       | `mov r11d, r12d`                | It copies the number in `r12d` into `r11d`. `r12d` keeps its number, the old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 95       | `.Quick_Sort_Look:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Look`. |
| 96       | `mov r9d, [rbx+r11*4]`          | It goes to the memory at the address in `rbx` plus `r11` times 4, reads 4 bytes and copies them into `r9d`. The memory keeps its number. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 97       | `cmp r9d, eax`                  | It compares the number in `r9d` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 98       | `jge .Quick_Sort_Skip`          | It asks: was the first number greater or equal, with a sign? The flags know it: yes means SF and OF are the same. If yes, the program goes on at `.Quick_Sort_Skip`. If no, it simply goes on with the next line. |
| 99       | `mov r8d, [rbx+r10*4]`          | It goes to the memory at the address in `rbx` plus `r10` times 4, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 100      | `mov [rbx+r10*4], r9d`          | It copies the number in `r9d` into the memory at the address in `rbx` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 101      | `mov [rbx+r11*4], r8d`          | It copies the number in `r8d` into the memory at the address in `rbx` plus `r11` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 102      | `inc r10d`                      | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 103      | `.Quick_Sort_Skip:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Skip`. |
| 104      | `inc r11d`                      | It adds 1 to `r11d` (4 bytes). Writing to `r11d` sets the upper half of `r11` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 105      | `cmp r11d, r13d`                | It compares the number in `r11d` (4 bytes) with the number in `r13d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 106      | `jl .Quick_Sort_Look`           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Quick_Sort_Look`. If no, it simply goes on with the next line. |
| 107      | `mov r8d, [rbx+r10*4]`          | It goes to the memory at the address in `rbx` plus `r10` times 4, reads 4 bytes and copies them into `r8d`. The memory keeps its number. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 108      | `mov [rbx+r10*4], eax`          | It copies the number in `eax` into the memory at the address in `rbx` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 109      | `mov [rbx+r13*4], r8d`          | It copies the number in `r8d` into the memory at the address in `rbx` plus `r13` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 110      | `.Quick_Sort_Sides:`            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Sides`. |
| 111      | `mov r14d, r10d`                | It copies the number in `r10d` into `r14d`. `r10d` keeps its number, the old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 112      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 113      | `mov edx, r12d`                 | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 114      | `lea r8d, [r14-1]`              | It works out the address in `r14` minus 1 and puts this address into `r8d`. It only calculates: it does not read the memory. No flag changes. |
| 115      | `call Quick_Sort`               | It calls the function `Quick_Sort`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Quick_Sort`. When `Quick_Sort` is done, its `ret` comes back to the next line. What `Quick_Sort` does: Sorts a part of a list. |
| 116      | `mov rcx, rbx`                  | It copies the number in `rbx` into `rcx`. `rbx` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 117      | `lea edx, [r14+1]`              | It works out the address in `r14` plus 1 and puts this address into `edx`. It only calculates: it does not read the memory. No flag changes. |
| 118      | `mov r8d, r13d`                 | It copies the number in `r13d` into `r8d`. `r13d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 119      | `call Quick_Sort`               | It calls the function `Quick_Sort`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Quick_Sort`. When `Quick_Sort` is done, its `ret` comes back to the next line. What `Quick_Sort` does: Sorts a part of a list. |
| 120      | `.Quick_Sort_Pop_Registers:`    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Quick_Sort_Pop_Registers`. |
| 121      | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 122      | `pop r14`                       | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 123      | `pop r13`                       | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 124      | `pop r12`                       | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 125      | `pop rbx`                       | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 126      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 136      | `main:`                         | The function `main` begins here. What it does: Sorts six numbers. |
| 137      | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 138      | `sub rsp, 40`                   | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 139      | `lea rcx, [Numbers]`            | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 140      | `mov edx, 6`                    | It puts the number 6 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 141      | `call Show_List`                | It calls the function `Show_List`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_List`. When `Show_List` is done, its `ret` comes back to the next line. What `Show_List` does: Shows all numbers of a list in one line. |
| 142      | `lea rcx, [Numbers]`            | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 143      | `mov edx, 0`                    | It puts the number 0 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 144      | `mov r8d, 5`                    | It puts the number 5 into `r8d`. The old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 145      | `call Quick_Sort`               | It calls the function `Quick_Sort`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Quick_Sort`. When `Quick_Sort` is done, its `ret` comes back to the next line. What `Quick_Sort` does: Sorts a part of a list. |
| 146      | `lea rcx, [Numbers]`            | It works out the address of `Numbers` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 147      | `mov edx, 6`                    | It puts the number 6 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 148      | `call Show_List`                | It calls the function `Show_List`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_List`. When `Show_List` is done, its `ret` comes back to the next line. What `Show_List` does: Shows all numbers of a list in one line. |
| 149      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 150      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 151      | `add rsp, 40`                   | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 152      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `quick` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK058
PS> nasm -f win64 quick.asm
PS> gcc quick.obj -o quick.exe
PS> gdb -q .\quick.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff7e234150d in main ()
(gdb) x/i $rip
=> 0x7ff7e234150d <main>:    sub    rsp,0x28
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 58 quick
```

#### Step 1 of 392, line 138: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e234150d <main>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341511     <main+4>
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x79df50           7987024                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 40 = 6291040 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe60`. `rip` was `0x7ff7e234150d` and is now `0x7ff7e2341511`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 392, line 139: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff7e2341511 <main+4>:    lea    rcx,[rip+0x1aec]        # 0x7ff7e2343004 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341518     <main+11>
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784                eflags 0x206              [ PF IF ]
* rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x79df50           7987024                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343004` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff7e2343004`. `rip` was `0x7ff7e2341511` and is now `0x7ff7e2341518`. The instruction is 7 bytes long (`48 8d 0d ec 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 392, line 140: `mov edx, 6`

*load the count*

```text
(gdb) x/i $rip
=> 0x7ff7e2341518 <main+11>:    mov    edx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e234151d     <main+16>
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784                eflags 0x206              [ PF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
* rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `6` into `edx`. That fills 4 bytes. Before, `edx` held `0x79df50`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x79df50` and is now `0x6`. `rip` was `0x7ff7e2341518` and is now `0x7ff7e234151d`. The instruction is 5 bytes long (`ba 06 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 392, line 141: `call Show_List`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e234151d <main+16>:    call   0x7ff7e2341450 <Show_List.Show_List_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341450     <Show_List.Show_Lis…
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784                eflags 0x206              [ PF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7e2341522    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7e2347040    0x0000000000000001
0x5ffe88:    0x00007ff7e23410c9    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e2341522`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_List`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7e234151d` and is now `0x7ff7e2341450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `22 15 34 e2 f7 7f 00 00`. As a number that is `0x7ff7e2341522`.

#### Step 5 of 392, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341450 <Show_List.Show_List_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341451     <Show_List.Show_Lis…
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784                eflags 0x206              [ PF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff7e2347040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff7e2341450` and is now `0x7ff7e2341451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 34 e2 f7 7f 00 00`. As a number that is `0x7ff7e2347040`.

#### Step 6 of 392, line 47: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341451 <Show_List.Show_List_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341453     <Show_List.Show_Lis…
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784                eflags 0x206              [ PF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff7e2347040
0x5ffe58:    0x00007ff7e2341522    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7e2347040    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e2341451` and is now `0x7ff7e2341453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 7 of 392, line 48: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341453 <Show_List.Show_List_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341455     <Show_List.Show_Lis…
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784                eflags 0x206              [ PF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 7987024 (in hex `0x79df50`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff7e2341453` and is now `0x7ff7e2341455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `50 df 79 00 00 00 00 00`. As a number that is 7987024 (in hex `0x79df50`).

#### Step 8 of 392, line 49: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341455 <Show_List.Show_List_Push_Registers+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341459     <Show_List.Show_Lis…
  rbx 0x7ff7e2347040     140702628737088        r9  0x7a3838           8009784              * eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff7e2341455` and is now `0x7ff7e2341459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 9 of 392, line 50: `mov rbx, rcx`

*keep the address*

```text
(gdb) x/i $rip
=> 0x7ff7e2341459 <Show_List.Show_List_Push_Registers+9>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e234145c     <Show_List.Show_Lis…
* rbx 0x7ff7e2343004     140702628720644        r9  0x7a3838           8009784                eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff7e2343004`. Before, `rbx` held `0x7ff7e2347040`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7e2347040` and is now `0x7ff7e2343004`. `rip` was `0x7ff7e2341459` and is now `0x7ff7e234145c`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 392, line 51: `mov r12d, edx`

*keep the count*

```text
(gdb) x/i $rip
=> 0x7ff7e234145c <Show_List.Show_List_Push_Registers+12>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e234145f     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x7a3838           8009784                eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `6`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x6`. `rip` was `0x7ff7e234145c` and is now `0x7ff7e234145f`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 392, line 52: `mov r13d, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x7ff7e234145f <Show_List.Show_List_Push_Registers+15>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341465     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x7a3838           8009784                eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `0x79df50`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x79df50` and is now `0x0`. `rip` was `0x7ff7e234145f` and is now `0x7ff7e2341465`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 392, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7e2341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff7e2343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e234146c     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x7a3838           8009784                eflags 0x202              [ IF ]
* rcx 0x7ff7e2343000     140702628720640        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
  rdx 0x6                6                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x7ff7e2343004` and is now `0x7ff7e2343000`. `rip` was `0x7ff7e2341465` and is now `0x7ff7e234146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 392, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e234146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff7e2347170     140702628737392        r8  0x7a7250           8024656              * rip    0x7ff7e2341470     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x7a3838           8009784                eflags 0x202              [ IF ]
  rcx 0x7ff7e2343000     140702628720640        r10 0xfb1db5abf1cc     276105020568012        cs     0x33               51
* rdx 0x32               50                     r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r13` holds `0`. It calculates `rbx+r13*4` and gets `0x7ff7e2343004`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 50 (in hex `0x32`). Before, `edx` held `6`. That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x6` and is now `0x32`. `rip` was `0x7ff7e234146c` and is now `0x7ff7e2341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343004` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 14 of 392, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e2341470 <Show_List.Show_List_Next+11>:    call   0x7ff7e23426a0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341475     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644      * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x00000000007a7250    0x00000000007a3838
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff7e2347170` and is now `0x3`. `rcx` was `0x7ff7e2343000` and is now `0x5ffd70`. `rdx` was `0x32` and is now `0x10000`. `r8` was `0x7a7250` and is now `0x7ffffffffffffffc`. `r9` was `0x7a3838` and is now `0x2042`. `r10` was `0xfb1db5abf1cc` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x5ffc70`. `rip` was `0x7ff7e2341470` and is now `0x7ff7e2341475`. The instruction is 5 bytes long (`e8 2b 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 392, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7e2341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341478     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x00000000007a7250    0x00000000007a3838
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff7e2341475` and is now `0x7ff7e2341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 392, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7e2341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234147b     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x00000000007a7250    0x00000000007a3838
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `1`, with `r12d`, which holds `6`. Secretly it subtracts: 1 − 6 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e2341478` and is now `0x7ff7e234147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 392, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e234147b <Show_List.Show_List_Next+22>:    jl     0x7ff7e2341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341465     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x00000000007a7250    0x00000000007a3838
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e234147b` and is now `0x7ff7e2341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 392, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7e2341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff7e2343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234146c     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7e2343000     140702628720640        r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x00000000007a7250    0x00000000007a3838
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff7e2343000`. `rip` was `0x7ff7e2341465` and is now `0x7ff7e234146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 392, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e234146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341470     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343000     140702628720640        r10 0x1                1                      cs     0x33               51
* rdx 0x14               20                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000032
0x5ffe30:    0x00000000007a7250    0x00000000007a3838
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r13` holds `1`. It calculates `rbx+r13*4` and gets `0x7ff7e2343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 20 (in hex `0x14`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x14`. `rip` was `0x7ff7e234146c` and is now `0x7ff7e2341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343008` (`Numbers+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 20 of 392, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e2341470 <Show_List.Show_List_Next+11>:    call   0x7ff7e23426a0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341475     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800              * r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7e2343000` and is now `0x5ffd70`. `rdx` was `0x14` and is now `0x10000`. `r10` was `0x1` and is now `0x5ffa3e`. `rip` was `0x7ff7e2341470` and is now `0x7ff7e2341475`. The instruction is 5 bytes long (`e8 2b 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 392, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7e2341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341478     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x7ff7e2341475` and is now `0x7ff7e2341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 392, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7e2341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234147b     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `2`, with `r12d`, which holds `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e2341478` and is now `0x7ff7e234147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 392, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e234147b <Show_List.Show_List_Next+22>:    jl     0x7ff7e2341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341465     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e234147b` and is now `0x7ff7e2341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 392, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7e2341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff7e2343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234146c     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff7e2343000`. `rip` was `0x7ff7e2341465` and is now `0x7ff7e234146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 392, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e234146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff7e234300c
0x7ff7e234300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341470     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x50               80                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000014
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/4xb 0x7ff7e234300c
0x7ff7e234300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r13` holds `2`. It calculates `rbx+r13*4` and gets `0x7ff7e234300c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 80 (in hex `0x50`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x50`. `rip` was `0x7ff7e234146c` and is now `0x7ff7e2341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e234300c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 26 of 392, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e2341470 <Show_List.Show_List_Next+11>:    call   0x7ff7e23426a0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341475     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7e2343000` and is now `0x5ffd70`. `rdx` was `0x50` and is now `0x10000`. `rip` was `0x7ff7e2341470` and is now `0x7ff7e2341475`. The instruction is 5 bytes long (`e8 2b 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 392, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7e2341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341478     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x7ff7e2341475` and is now `0x7ff7e2341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 392, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7e2341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234147b     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `3`, with `r12d`, which holds `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e2341478` and is now `0x7ff7e234147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 392, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e234147b <Show_List.Show_List_Next+22>:    jl     0x7ff7e2341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341465     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e234147b` and is now `0x7ff7e2341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 392, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7e2341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff7e2343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234146c     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff7e2343000`. `rip` was `0x7ff7e2341465` and is now `0x7ff7e234146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 392, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e234146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff7e2343010
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341470     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0xa                10                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x0000000000000050
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/4xb 0x7ff7e2343010
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r13` holds `3`. It calculates `rbx+r13*4` and gets `0x7ff7e2343010`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0xa`. `rip` was `0x7ff7e234146c` and is now `0x7ff7e2341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343010` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 32 of 392, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e2341470 <Show_List.Show_List_Next+11>:    call   0x7ff7e23426a0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341475     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7e2343000` and is now `0x5ffd70`. `rdx` was `0xa` and is now `0x10000`. `rip` was `0x7ff7e2341470` and is now `0x7ff7e2341475`. The instruction is 5 bytes long (`e8 2b 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 392, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7e2341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341478     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x4                4                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r13` was `0x3` and is now `0x4`. `rip` was `0x7ff7e2341475` and is now `0x7ff7e2341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 392, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7e2341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234147b     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `4`, with `r12d`, which holds `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e2341478` and is now `0x7ff7e234147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 392, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e234147b <Show_List.Show_List_Next+22>:    jl     0x7ff7e2341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341465     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e234147b` and is now `0x7ff7e2341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 392, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7e2341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff7e2343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234146c     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff7e2343000`. `rip` was `0x7ff7e2341465` and is now `0x7ff7e234146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 392, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e234146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff7e2343014
0x7ff7e2343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341470     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x3c               60                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000000a
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/4xb 0x7ff7e2343014
0x7ff7e2343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r13` holds `4`. It calculates `rbx+r13*4` and gets `0x7ff7e2343014`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 60 (in hex `0x3c`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x3c`. `rip` was `0x7ff7e234146c` and is now `0x7ff7e2341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343014` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 38 of 392, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e2341470 <Show_List.Show_List_Next+11>:    call   0x7ff7e23426a0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341475     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x4                4                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7e2343000` and is now `0x5ffd70`. `rdx` was `0x3c` and is now `0x10000`. `rip` was `0x7ff7e2341470` and is now `0x7ff7e2341475`. The instruction is 5 bytes long (`e8 2b 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 392, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7e2341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341478     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r13` was `0x4` and is now `0x5`. `rip` was `0x7ff7e2341475` and is now `0x7ff7e2341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 392, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7e2341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234147b     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `5`, with `r12d`, which holds `6`. Secretly it subtracts: 5 − 6 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e2341478` and is now `0x7ff7e234147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 392, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e234147b <Show_List.Show_List_Next+22>:    jl     0x7ff7e2341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341465     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_List_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e234147b` and is now `0x7ff7e2341465`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 392, line 54: `lea rcx, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff7e2341465 <Show_List.Show_List_Next>:    lea    rcx,[rip+0x1b94]        # 0x7ff7e2343000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234146c     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343000` goes into `rcx`. This is the address of `Form`.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0x7ff7e2343000`. `rip` was `0x7ff7e2341465` and is now `0x7ff7e234146c`. The instruction is 7 bytes long (`48 8d 0d 94 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 392, line 55: `mov edx, [rbx+r13*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e234146c <Show_List.Show_List_Next+7>:    mov    edx,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff7e2343018
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341470     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343000     140702628720640        r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x1e               30                     r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000003c
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/4xb 0x7ff7e2343018
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x7ff7e2343018`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `edx`. The number is 30 (in hex `0x1e`). Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x1e`. `rip` was `0x7ff7e234146c` and is now `0x7ff7e2341470`. The instruction is 4 bytes long (`42 8b 14 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343018` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 44 of 392, line 56: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff7e2341470 <Show_List.Show_List_Next+11>:    call   0x7ff7e23426a0 <printf>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341475     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
* rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff7e2343000` and is now `0x5ffd70`. `rdx` was `0x1e` and is now `0x10000`. `rip` was `0x7ff7e2341470` and is now `0x7ff7e2341475`. The instruction is 5 bytes long (`e8 2b 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 392, line 57: `inc r13d`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff7e2341475 <Show_List.Show_List_Next+16>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341478     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x6                6                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r13d` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `r13` was `0x5` and is now `0x6`. `rip` was `0x7ff7e2341475` and is now `0x7ff7e2341478`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 392, line 58: `cmp r13d, r12d`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff7e2341478 <Show_List.Show_List_Next+19>:    cmp    r13d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234147b     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r13d`, which holds `6`, with `r12d`, which holds `6`. Secretly it subtracts: 6 − 6 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e2341478` and is now `0x7ff7e234147b`. The instruction is 3 bytes long (`45 39 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 392, line 59: `jl .Show_List_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e234147b <Show_List.Show_List_Next+22>:    jl     0x7ff7e2341465 <Show_List.Show_List_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234147d     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd70           6290800                r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7e234147b` and is now `0x7ff7e234147d`. The instruction is 2 bytes long (`7c e8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 392, line 60: `mov ecx, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff7e234147d <Show_List.Show_List_Next+24>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341482     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x2042             8258                   eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x5ffa3e           6289982                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffd70`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffd70` and is now `0xa`. `rip` was `0x7ff7e234147d` and is now `0x7ff7e2341482`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 392, line 61: `call putchar`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff7e2341482 <Show_List.Show_List_Next+29>:    call   0x7ff7e2342830 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341487     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644      * r9  0x1                1                    * eflags 0x202              [ IF ]
* rcx 0x5ffdd0           6290896              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000002042
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffdd0`. `r9` was `0x2042` and is now `0x1`. `r10` was `0x5ffa3e` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff7e2341482` and is now `0x7ff7e2341487`. The instruction is 5 bytes long (`e8 a9 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 392, line 63: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341487 <Show_List.Show_List_Pop_Registers>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234148b     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x6                6                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 32 = 6291008 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff7e2341487` and is now `0x7ff7e234148b`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 392, line 64: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e234148b <Show_List.Show_List_Pop_Registers+4>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234148d     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x6                6                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff7e2347040
0x5ffe58:    0x00007ff7e2341522    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7e2347040    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7987024 (in hex `0x79df50`). Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `r13` was `0x6` and is now `0x79df50`. `rip` was `0x7ff7e234148b` and is now `0x7ff7e234148d`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `50 df 79 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 392, line 65: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e234148d <Show_List.Show_List_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234148f     <Show_List.Show_Lis…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341522
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x6` and is now `0x1`. `rip` was `0x7ff7e234148d` and is now `0x7ff7e234148f`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 392, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e234148f <Show_List.Show_List_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341490     <Show_List.Show_Lis…
* rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7e2341522    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7e2347040    0x0000000000000001
0x5ffe88:    0x00007ff7e23410c9    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff7e2347040`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x7ff7e2343004` and is now `0x7ff7e2347040`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff7e234148f` and is now `0x7ff7e2341490`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `40 70 34 e2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 54 of 392, line 67: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff7e2341490 <Show_List.Show_List_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341522     <main+21>
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7e2341522`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff7e2341490` and is now `0x7ff7e2341522`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `22 15 34 e2 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 392, line 142: `lea rcx, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff7e2341522 <main+21>:    lea    rcx,[rip+0x1adb]        # 0x7ff7e2343004 <Numbers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e2341529     <main+28>
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff7e2343004` goes into `rcx`. This is the address of `Numbers`.
- **Registers:**  `rcx` was `0x5ffdd0` and is now `0x7ff7e2343004`. `rip` was `0x7ff7e2341522` and is now `0x7ff7e2341529`. The instruction is 7 bytes long (`48 8d 0d db 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 392, line 143: `mov edx, 0`

*first index*

```text
(gdb) x/i $rip
=> 0x7ff7e2341529 <main+28>:    mov    edx,0x0
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7e234152e     <main+33>
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `0` into `edx`. That fills 4 bytes. Before, `edx` held 65536 (in hex `0x10000`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x10000` and is now `0x0`. `rip` was `0x7ff7e2341529` and is now `0x7ff7e234152e`. The instruction is 5 bytes long (`ba 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 392, line 144: `mov r8d, 5`

*last index*

```text
(gdb) x/i $rip
=> 0x7ff7e234152e <main+33>:    mov    r8d,0x5
(gdb) stepi
(gdb) info registers
  rax 0xa                10                   * r8  0x5                5                    * rip    0x7ff7e2341534     <main+39>
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It puts the number `5` into `r8d`. That fills 4 bytes. Before, `r8d` held `0xfffffffc` (with a sign that is -4). That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7ffffffffffffffc` and is now `0x5`. `rip` was `0x7ff7e234152e` and is now `0x7ff7e2341534`. The instruction is 6 bytes long (`41 b8 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 392, line 145: `call Quick_Sort`

*sort everything*

```text
(gdb) x/i $rip
=> 0x7ff7e2341534 <main+39>:    call   0x7ff7e2341491 <Quick_Sort.Quick_Sort_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e2341491     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff7e2341539    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7e2347040    0x0000000000000001
0x5ffe88:    0x00007ff7e23410c9    0x00007ff700000002
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff7e2341539`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Quick_Sort`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff7e2341534` and is now `0x7ff7e2341491`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `39 15 34 e2 f7 7f 00 00`. As a number that is `0x7ff7e2341539`.

#### Step 59 of 392, line 81: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341491 <Quick_Sort.Quick_Sort_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e2341492     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341539
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
0x5ffe80:    0x0000000000000001    0x00007ff7e23410c9
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `0x7ff7e2347040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff7e2341491` and is now `0x7ff7e2341492`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `40 70 34 e2 f7 7f 00 00`. As a number that is `0x7ff7e2347040`.

#### Step 60 of 392, line 82: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341492 <Quick_Sort.Quick_Sort_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e2341494     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x00007ff7e2347040
0x5ffe58:    0x00007ff7e2341539    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff7e2347040    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff7e2341492` and is now `0x7ff7e2341494`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 61 of 392, line 83: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341494 <Quick_Sort.Quick_Sort_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e2341496     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000079df50    0x0000000000000001
0x5ffe50:    0x00007ff7e2347040    0x00007ff7e2341539
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff7e2347040
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number 7987024 (in hex `0x79df50`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff7e2341494` and is now `0x7ff7e2341496`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `50 df 79 00 00 00 00 00`. As a number that is 7987024 (in hex `0x79df50`).

#### Step 62 of 392, line 84: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341496 <Quick_Sort.Quick_Sort_Push_Registers+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e2341498     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000000    0x000000000079df50
0x5ffe48:    0x0000000000000001    0x00007ff7e2347040
0x5ffe58:    0x00007ff7e2341539    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff7e2341496` and is now `0x7ff7e2341498`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 63 of 392, line 85: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff7e2341498 <Quick_Sort.Quick_Sort_Push_Registers+7>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e234149c     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2347040     140702628737088        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `rsp` held 6291000 (in hex `0x5ffe38`). The processor calculates 6291000 − 40 = 6290960 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe10`. `rip` was `0x7ff7e2341498` and is now `0x7ff7e234149c`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 392, line 86: `mov rbx, rcx`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x7ff7e234149c <Quick_Sort.Quick_Sort_Push_Registers+11>:    mov    rbx,rcx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e234149f     <Quick_Sort.Quick_S…
* rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rcx` into `rbx`. The number is `0x7ff7e2343004`. Before, `rbx` held `0x7ff7e2347040`. That old number is gone now. `rcx` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x7ff7e2347040` and is now `0x7ff7e2343004`. `rip` was `0x7ff7e234149c` and is now `0x7ff7e234149f`. The instruction is 3 bytes long (`48 89 cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 392, line 87: `mov r12d, edx`

*keep the first index*

```text
(gdb) x/i $rip
=> 0x7ff7e234149f <Quick_Sort.Quick_Sort_Push_Registers+14>:    mov    r12d,edx
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e23414a2     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                    * r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x79df50           7987024                es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `edx` into `r12d`. The number is `0`. Before, `r12d` held `1`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x7ff7e234149f` and is now `0x7ff7e23414a2`. The instruction is 3 bytes long (`41 89 d4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 392, line 88: `mov r13d, r8d`

*keep the last index*

```text
(gdb) x/i $rip
=> 0x7ff7e23414a2 <Quick_Sort.Quick_Sort_Push_Registers+17>:    mov    r13d,r8d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e23414a5     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                   * r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r8d` into `r13d`. The number is `5`. Before, `r13d` held `0x79df50`. That old number is gone now. `r8d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x79df50` and is now `0x5`. `rip` was `0x7ff7e23414a2` and is now `0x7ff7e23414a5`. The instruction is 3 bytes long (`45 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 392, line 89: `cmp r12d, r13d`

*is there only one number?*

```text
(gdb) x/i $rip
=> 0x7ff7e23414a5 <Quick_Sort.Quick_Sort_Push_Registers+20>:    cmp    r12d,r13d
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e23414a8     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                    * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r12d`, which holds `0`, with `r13d`, which holds `5`. Secretly it subtracts: 0 − 5 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414a5` and is now `0x7ff7e23414a8`. The instruction is 3 bytes long (`45 39 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 392, line 90: `jge .Quick_Sort_Pop_Registers`

*yes, it is sorted*

```text
(gdb) x/i $rip
=> 0x7ff7e23414a8 <Quick_Sort.Quick_Sort_Push_Registers+23>:    jge    0x7ff7e2341501 <Quick_Sort.Quick_Sort_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x5                5                    * rip    0x7ff7e23414aa     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7e23414a8` and is now `0x7ff7e23414aa`. The instruction is 2 bytes long (`7d 57`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 392, line 92: `mov eax, [rbx+r13*4]`

*the last number is the judge*

```text
(gdb) x/i $rip
=> 0x7ff7e23414aa <Quick_Sort.Quick_Sort_Split>:    mov    eax,DWORD PTR [rbx+r13*4]
(gdb) x/4xb 0x7ff7e2343018
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414ae     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343018
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r13` holds `5`. It calculates `rbx+r13*4` and gets `0x7ff7e2343018`. That is the place that we call `Numbers+20`. It copies 4 bytes from the memory at `[rbx+r13*4]` into `eax`. The number is 30 (in hex `0x1e`). Before, `eax` held 10 (in hex `0xa`). That old number is gone now. The memory at `[rbx+r13*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xa` and is now `0x1e`. `rip` was `0x7ff7e23414aa` and is now `0x7ff7e23414ae`. The instruction is 4 bytes long (`42 8b 04 ab`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343018` (`Numbers+20`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 70 of 392, line 93: `mov r10d, r12d`

*the next small one goes here*

```text
(gdb) x/i $rip
=> 0x7ff7e23414ae <Quick_Sort.Quick_Sort_Split+4>:    mov    r10d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414b1     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644      * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x5ffc70           6290544                ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r10d`. The number is `0`. Before, `r10d` held `0x15fe9e80`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x7ffd15fe9e80` and is now `0x0`. `rip` was `0x7ff7e23414ae` and is now `0x7ff7e23414b1`. The instruction is 3 bytes long (`45 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 392, line 94: `mov r11d, r12d`

*begin with the first number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b1 <Quick_Sort.Quick_Sort_Split+7>:    mov    r11d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414b4     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x1                1                      eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r11d`. The number is `0`. Before, `r11d` held `0x5ffc70`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x5ffc70` and is now `0x0`. `rip` was `0x7ff7e23414b1` and is now `0x7ff7e23414b4`. The instruction is 3 bytes long (`45 89 e3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 392, line 96: `mov r9d, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>:    mov    r9d,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414b8     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644      * r9  0x32               50                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r11` holds `0`. It calculates `rbx+r11*4` and gets `0x7ff7e2343004`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `r9d`. The number is 50 (in hex `0x32`). Before, `r9d` held `1`. That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x1` and is now `0x32`. `rip` was `0x7ff7e23414b4` and is now `0x7ff7e23414b8`. The instruction is 4 bytes long (`46 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343004` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 73 of 392, line 97: `cmp r9d, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b8 <Quick_Sort.Quick_Sort_Look+4>:    cmp    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414bb     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x32               50                   * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r9d`, which holds 50 (in hex `0x32`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 50 − 30 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414b8` and is now `0x7ff7e23414bb`. The instruction is 3 bytes long (`41 39 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 392, line 98: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x7ff7e23414bb <Quick_Sort.Quick_Sort_Look+7>:    jge    0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414cc     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x32               50                     eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7e23414bb` and is now `0x7ff7e23414cc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 392, line 104: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414cf     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x32               50                   * eflags 0x202              [ IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r11` was `0x0` and is now `0x1`. `rip` was `0x7ff7e23414cc` and is now `0x7ff7e23414cf`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 392, line 105: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cf <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414d2     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x32               50                   * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `1`, with `r13d`, which holds `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414cf` and is now `0x7ff7e23414d2`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 392, line 106: `jl .Quick_Sort_Look`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e23414d2 <Quick_Sort.Quick_Sort_Skip+6>:    jl     0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414b4     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x32               50                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e23414d2` and is now `0x7ff7e23414b4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 392, line 96: `mov r9d, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>:    mov    r9d,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414b8     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644      * r9  0x14               20                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r11` holds `1`. It calculates `rbx+r11*4` and gets `0x7ff7e2343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `r9d`. The number is 20 (in hex `0x14`). Before, `r9d` held 50 (in hex `0x32`). That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x32` and is now `0x14`. `rip` was `0x7ff7e23414b4` and is now `0x7ff7e23414b8`. The instruction is 4 bytes long (`46 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343008` (`Numbers+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 79 of 392, line 97: `cmp r9d, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b8 <Quick_Sort.Quick_Sort_Look+4>:    cmp    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414bb     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r9d`, which holds 20 (in hex `0x14`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 20 − 30 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414b8` and is now `0x7ff7e23414bb`. The instruction is 3 bytes long (`41 39 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 392, line 98: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x7ff7e23414bb <Quick_Sort.Quick_Sort_Look+7>:    jge    0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x5                5                    * rip    0x7ff7e23414bd     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7e23414bb` and is now `0x7ff7e23414bd`. The instruction is 2 bytes long (`7d 0f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 392, line 99: `mov r8d, [rbx+r10*4]`

*load the one in front*

```text
(gdb) x/i $rip
=> 0x7ff7e23414bd <Quick_Sort.Quick_Sort_Look+9>:    mov    r8d,DWORD PTR [rbx+r10*4]
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                   * r8  0x32               50                   * rip    0x7ff7e23414c1     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x32    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r10` holds `0`. It calculates `rbx+r10*4` and gets `0x7ff7e2343004`. That is the place that we call `Numbers`. It copies 4 bytes from the memory at `[rbx+r10*4]` into `r8d`. The number is 50 (in hex `0x32`). Before, `r8d` held `5`. That old number is gone now. The memory at `[rbx+r10*4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5` and is now `0x32`. `rip` was `0x7ff7e23414bd` and is now `0x7ff7e23414c1`. The instruction is 4 bytes long (`46 8b 04 93`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343004` (`Numbers`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 82 of 392, line 100: `mov [rbx+r10*4], r9d`

*put the small one there*

```text
(gdb) x/i $rip
=> 0x7ff7e23414c1 <Quick_Sort.Quick_Sort_Look+13>:    mov    DWORD PTR [rbx+r10*4],r9d
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414c5     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343004
0x7ff7e2343004 <Numbers>:    0x14    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r10` holds `0`. It calculates `rbx+r10*4` and gets `0x7ff7e2343004`. That is the place that we call `Numbers`. It copies 4 bytes from `r9d` into the memory at `[rbx+r10*4]`. The number is 20 (in hex `0x14`). Before, the memory at `[rbx+r10*4]` held 50 (in hex `0x32`). That old number is gone now. `r9d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7e23414c1` and is now `0x7ff7e23414c5`. The instruction is 4 bytes long (`46 89 0c 93`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7e2343004` (`Numbers`) were `32 00 00 00` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 83 of 392, line 101: `mov [rbx+r11*4], r8d`

*put the other one here*

```text
(gdb) x/i $rip
=> 0x7ff7e23414c5 <Quick_Sort.Quick_Sort_Look+17>:    mov    DWORD PTR [rbx+r11*4],r8d
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414c9     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r11` holds `1`. It calculates `rbx+r11*4` and gets `0x7ff7e2343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from `r8d` into the memory at `[rbx+r11*4]`. The number is 50 (in hex `0x32`). Before, the memory at `[rbx+r11*4]` held 20 (in hex `0x14`). That old number is gone now. `r8d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7e23414c5` and is now `0x7ff7e23414c9`. The instruction is 4 bytes long (`46 89 04 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7e2343008` (`Numbers+4`) were `14 00 00 00` and are now `32 00 00 00`. The lowest byte stands first. As a number that is 50 (in hex `0x32`).

#### Step 84 of 392, line 102: `inc r10d`

*one small number more*

```text
(gdb) x/i $rip
=> 0x7ff7e23414c9 <Quick_Sort.Quick_Sort_Look+21>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cc     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                   * eflags 0x203              [ CF IF ]
  rcx 0x7ff7e2343004     140702628720644      * r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x7ff7e23414c9` and is now `0x7ff7e23414cc`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 392, line 104: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cf     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                     eflags 0x203              [ CF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                    * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r11` was `0x1` and is now `0x2`. `rip` was `0x7ff7e23414cc` and is now `0x7ff7e23414cf`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 392, line 105: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cf <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414d2     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                   * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `2`, with `r13d`, which holds `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414cf` and is now `0x7ff7e23414d2`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 392, line 106: `jl .Quick_Sort_Look`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e23414d2 <Quick_Sort.Quick_Sort_Skip+6>:    jl     0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414b4     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x14               20                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e23414d2` and is now `0x7ff7e23414b4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 392, line 96: `mov r9d, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>:    mov    r9d,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x7ff7e234300c
0x7ff7e234300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414b8     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644      * r9  0x50               80                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e234300c
0x7ff7e234300c <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r11` holds `2`. It calculates `rbx+r11*4` and gets `0x7ff7e234300c`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `r9d`. The number is 80 (in hex `0x50`). Before, `r9d` held 20 (in hex `0x14`). That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x14` and is now `0x50`. `rip` was `0x7ff7e23414b4` and is now `0x7ff7e23414b8`. The instruction is 4 bytes long (`46 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e234300c` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 89 of 392, line 97: `cmp r9d, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b8 <Quick_Sort.Quick_Sort_Look+4>:    cmp    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414bb     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x50               80                   * eflags 0x212              [ AF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r9d`, which holds 80 (in hex `0x50`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 80 − 30 = 50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414b8` and is now `0x7ff7e23414bb`. The instruction is 3 bytes long (`41 39 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 392, line 98: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x7ff7e23414bb <Quick_Sort.Quick_Sort_Look+7>:    jge    0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cc     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x50               80                     eflags 0x212              [ AF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7e23414bb` and is now `0x7ff7e23414cc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 392, line 104: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cf     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x50               80                   * eflags 0x206              [ PF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                    * r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r11` was `0x2` and is now `0x3`. `rip` was `0x7ff7e23414cc` and is now `0x7ff7e23414cf`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 392, line 105: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cf <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414d2     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x50               80                   * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `3`, with `r13d`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414cf` and is now `0x7ff7e23414d2`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 392, line 106: `jl .Quick_Sort_Look`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e23414d2 <Quick_Sort.Quick_Sort_Skip+6>:    jl     0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414b4     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x50               80                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e23414d2` and is now `0x7ff7e23414b4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 392, line 96: `mov r9d, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>:    mov    r9d,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x7ff7e2343010
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414b8     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644      * r9  0xa                10                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343010
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r11` holds `3`. It calculates `rbx+r11*4` and gets `0x7ff7e2343010`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `r9d`. The number is 10 (in hex `0xa`). Before, `r9d` held 80 (in hex `0x50`). That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x50` and is now `0xa`. `rip` was `0x7ff7e23414b4` and is now `0x7ff7e23414b8`. The instruction is 4 bytes long (`46 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343010` (`Numbers+12`): `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 95 of 392, line 97: `cmp r9d, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b8 <Quick_Sort.Quick_Sort_Look+4>:    cmp    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414bb     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r9d`, which holds 10 (in hex `0xa`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 10 − 30 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414b8` and is now `0x7ff7e23414bb`. The instruction is 3 bytes long (`41 39 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 392, line 98: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x7ff7e23414bb <Quick_Sort.Quick_Sort_Look+7>:    jge    0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414bd     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 1, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff7e23414bb` and is now `0x7ff7e23414bd`. The instruction is 2 bytes long (`7d 0f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 392, line 99: `mov r8d, [rbx+r10*4]`

*load the one in front*

```text
(gdb) x/i $rip
=> 0x7ff7e23414bd <Quick_Sort.Quick_Sort_Look+9>:    mov    r8d,DWORD PTR [rbx+r10*4]
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414c1     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r10` holds `1`. It calculates `rbx+r10*4` and gets `0x7ff7e2343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rbx+r10*4]` into `r8d`. The number is 50 (in hex `0x32`). The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+r10*4]` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff7e23414bd` and is now `0x7ff7e23414c1`. The instruction is 4 bytes long (`46 8b 04 93`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343008` (`Numbers+4`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 98 of 392, line 100: `mov [rbx+r10*4], r9d`

*put the small one there*

```text
(gdb) x/i $rip
=> 0x7ff7e23414c1 <Quick_Sort.Quick_Sort_Look+13>:    mov    DWORD PTR [rbx+r10*4],r9d
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414c5     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343008
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r10` holds `1`. It calculates `rbx+r10*4` and gets `0x7ff7e2343008`. That is the place that we call `Numbers+4`. It copies 4 bytes from `r9d` into the memory at `[rbx+r10*4]`. The number is 10 (in hex `0xa`). Before, the memory at `[rbx+r10*4]` held 50 (in hex `0x32`). That old number is gone now. `r9d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7e23414c1` and is now `0x7ff7e23414c5`. The instruction is 4 bytes long (`46 89 0c 93`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7e2343008` (`Numbers+4`) were `32 00 00 00` and are now `0a 00 00 00`. The lowest byte stands first. As a number that is 10 (in hex `0xa`).

#### Step 99 of 392, line 101: `mov [rbx+r11*4], r8d`

*put the other one here*

```text
(gdb) x/i $rip
=> 0x7ff7e23414c5 <Quick_Sort.Quick_Sort_Look+17>:    mov    DWORD PTR [rbx+r11*4],r8d
(gdb) x/4xb 0x7ff7e2343010
0x7ff7e2343010 <Numbers+12>:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414c9     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                     eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343010
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r11` holds `3`. It calculates `rbx+r11*4` and gets `0x7ff7e2343010`. That is the place that we call `Numbers+12`. It copies 4 bytes from `r8d` into the memory at `[rbx+r11*4]`. The number is 50 (in hex `0x32`). Before, the memory at `[rbx+r11*4]` held 10 (in hex `0xa`). That old number is gone now. `r8d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff7e23414c5` and is now `0x7ff7e23414c9`. The instruction is 4 bytes long (`46 89 04 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff7e2343010` (`Numbers+12`) were `0a 00 00 00` and are now `32 00 00 00`. The lowest byte stands first. As a number that is 50 (in hex `0x32`).

#### Step 100 of 392, line 102: `inc r10d`

*one small number more*

```text
(gdb) x/i $rip
=> 0x7ff7e23414c9 <Quick_Sort.Quick_Sort_Look+21>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cc     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                   * eflags 0x203              [ CF IF ]
  rcx 0x7ff7e2343004     140702628720644      * r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x3                3                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r10d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r10` was `0x1` and is now `0x2`. `rip` was `0x7ff7e23414c9` and is now `0x7ff7e23414cc`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 392, line 104: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cf     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                     eflags 0x203              [ CF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                    * r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r11` was `0x3` and is now `0x4`. `rip` was `0x7ff7e23414cc` and is now `0x7ff7e23414cf`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 392, line 105: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cf <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414d2     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                   * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `4`, with `r13d`, which holds `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414cf` and is now `0x7ff7e23414d2`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 392, line 106: `jl .Quick_Sort_Look`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff7e23414d2 <Quick_Sort.Quick_Sort_Skip+6>:    jl     0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414b4     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0xa                10                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff7e23414d2` and is now `0x7ff7e23414b4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 392, line 96: `mov r9d, [rbx+r11*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b4 <Quick_Sort.Quick_Sort_Look>:    mov    r9d,DWORD PTR [rbx+r11*4]
(gdb) x/4xb 0x7ff7e2343014
0x7ff7e2343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414b8     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644      * r9  0x3c               60                     eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/4xb 0x7ff7e2343014
0x7ff7e2343014 <Numbers+16>:    0x3c    0x00    0x00    0x00
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7ff7e2343004` and `r11` holds `4`. It calculates `rbx+r11*4` and gets `0x7ff7e2343014`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rbx+r11*4]` into `r9d`. The number is 60 (in hex `0x3c`). Before, `r9d` held 10 (in hex `0xa`). That old number is gone now. The memory at `[rbx+r11*4]` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0xa` and is now `0x3c`. `rip` was `0x7ff7e23414b4` and is now `0x7ff7e23414b8`. The instruction is 4 bytes long (`46 8b 0c 9b`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff7e2343014` (`Numbers+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 105 of 392, line 97: `cmp r9d, eax`

*is it smaller than the judge?*

```text
(gdb) x/i $rip
=> 0x7ff7e23414b8 <Quick_Sort.Quick_Sort_Look+4>:    cmp    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414bb     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x3c               60                   * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r9d`, which holds 60 (in hex `0x3c`), with `eax`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 60 − 30 = 30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414b8` and is now `0x7ff7e23414bb`. The instruction is 3 bytes long (`41 39 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 392, line 98: `jge .Quick_Sort_Skip`

*no, it may stay*

```text
(gdb) x/i $rip
=> 0x7ff7e23414bb <Quick_Sort.Quick_Sort_Look+7>:    jge    0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cc     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x3c               60                     eflags 0x216              [ PF AF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x4                4                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was greater or equal, with a sign? That is so when SF and OF are the same. Right now `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Quick_Sort_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff7e23414bb` and is now `0x7ff7e23414cc`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 392, line 104: `inc r11d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cc <Quick_Sort.Quick_Sort_Skip>:    inc    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414cf     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x3c               60                   * eflags 0x206              [ PF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                    * r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `r11d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r11` was `0x4` and is now `0x5`. `rip` was `0x7ff7e23414cc` and is now `0x7ff7e23414cf`. The instruction is 3 bytes long (`41 ff c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 392, line 105: `cmp r11d, r13d`

*compare with the last index*

```text
(gdb) x/i $rip
=> 0x7ff7e23414cf <Quick_Sort.Quick_Sort_Skip+3>:    cmp    r11d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x1e               30                     r8  0x32               50                   * rip    0x7ff7e23414d2     <Quick_Sort.Quick_S…
  rbx 0x7ff7e2343004     140702628720644        r9  0x3c               60                   * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff7e2343004     140702628720644        r10 0x2                2                      cs     0x33               51
  rdx 0x0                0                      r11 0x5                5                      ss     0x2b               43
  rsi 0x1                1                      r12 0x0                0                      ds     0x2b               43
  rdi 0x3e               62                     r13 0x5                5                      es     0x2b               43
  rbp 0x7ff7e2347048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x79ded0           7986896                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff7e2343004    0x00007ff7e2341487
0x5ffe20:    0x00000000005ffe90    0x000000000000001e
0x5ffe30:    0x7ffffffffffffffc    0x0000000000000000
0x5ffe40:    0x000000000079df50    0x0000000000000001
(gdb) x/28xb 0x7ff7e2343000
0x7ff7e2343000 <__data_start__>:    0x25    0x64    0x20    0x00    0x14    0x00    0x00    0x00
0x7ff7e2343008 <Numbers+4>:    0x0a    0x00    0x00    0x00    0x50    0x00    0x00    0x00
0x7ff7e2343010 <Numbers+12>:    0x32    0x00    0x00    0x00    0x3c    0x00    0x00    0x00
0x7ff7e2343018 <Numbers+20>:    0x1e    0x00    0x00    0x00
```

- **What:** `cmp` compares `r11d`, which holds `5`, with `r13d`, which holds `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff7e23414cf` and is now `0x7ff7e23414d2`. The instruction is 3 bytes long (`45 39 eb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 91 to 150 of the 405 steps of `insertion`.** You find all of them in the extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf).

**This page shows the steps 1 to 108 of the 392 steps of `quick`.** You find all of them in the extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf).

---

## More Programs

The extra book [42-sorting.pdf](../textbook/steps/42-sorting.pdf) shows the steps of the other programs of this chapter, too: `broken` (125), `counting` (142), `far` (139), `fixed` (129), `merge` (126), `order` (17).

[Back to Week 58](WEEK058.md)
