# Week 39a: Every Line and Every Step in GDB

This is the second notebook of [Week 39](WEEK039.md), *The Windows x64 Calling Convention: Alignment, Shadow Space and the C Library*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 38a](../WEEK038/WEEK038a.md) has stopped. There you also find the source code of `many`, and the way into `gdb`.

#### Step 2 of 13, line 44: `lea rcx, [Text]`

*place 1: the line*

```text
(gdb) x/i $rip
=> 0x7ff629e61454 <main.main_Registers>:    lea    rcx,[rip+0x1ba5]        # 0x7ff629e63000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x7171c0           7434688              * rip    0x7ff629e6145b     <main.main_Register…
  rbx 0x7ff629e67040     140695241650240        r9  0x7136d8           7419608                eflags 0x202              [ IF ]
* rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x70ded0           7397072                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff629e67040
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff629e63000` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff629e63000`. `rip` was `0x7ff629e61454` and is now `0x7ff629e6145b`. The instruction is 7 bytes long (`48 8d 0d a5 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 13, line 45: `mov edx, 1`

*place 2: first number*

```text
(gdb) x/i $rip
=> 0x7ff629e6145b <main.main_Registers+7>:    mov    edx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x7171c0           7434688              * rip    0x7ff629e61460     <main.main_Register…
  rbx 0x7ff629e67040     140695241650240        r9  0x7136d8           7419608                eflags 0x202              [ IF ]
  rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
* rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff629e67040
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `1` into `edx`. That fills 4 bytes. Before, `edx` held `0x70ded0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x70ded0` and is now `0x1`. `rip` was `0x7ff629e6145b` and is now `0x7ff629e61460`. The instruction is 5 bytes long (`ba 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 13, line 46: `mov r8d, 2`

*place 3: second number*

```text
(gdb) x/i $rip
=> 0x7ff629e61460 <main.main_Registers+12>:    mov    r8d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544      * r8  0x2                2                    * rip    0x7ff629e61466     <main.main_Register…
  rbx 0x7ff629e67040     140695241650240        r9  0x7136d8           7419608                eflags 0x202              [ IF ]
  rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff629e67040
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `2` into `r8d`. That fills 4 bytes. Before, `r8d` held `0x7171c0`. That old number is gone now. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x7171c0` and is now `0x2`. `rip` was `0x7ff629e61460` and is now `0x7ff629e61466`. The instruction is 6 bytes long (`41 b8 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 13, line 47: `mov r9d, 3`

*place 4: third number*

```text
(gdb) x/i $rip
=> 0x7ff629e61466 <main.main_Registers+18>:    mov    r9d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x2                2                    * rip    0x7ff629e6146c     <main.main_Stack>
  rbx 0x7ff629e67040     140695241650240      * r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff629e67040
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `3` into `r9d`. That fills 4 bytes. Before, `r9d` held `0x7136d8`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7136d8` and is now `0x3`. `rip` was `0x7ff629e61466` and is now `0x7ff629e6146c`. The instruction is 6 bytes long (`41 b9 03 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 13, line 49: `mov qword [rsp+32], 4`

*place 5: fourth number*

```text
(gdb) x/i $rip
=> 0x7ff629e6146c <main.main_Stack>:    mov    QWORD PTR [rsp+0x20],0x4
(gdb) x/8xb 0x5ffe60
0x5ffe60:    0x20    0x9e    0xfe    0x15    0xfd    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x2                2                    * rip    0x7ff629e61475     <main.main_Stack+9>
  rbx 0x7ff629e67040     140695241650240        r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff629e67040
(gdb) x/8xb 0x5ffe60
0x5ffe60:    0x04    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x20` and gets `0x5ffe60`. It puts the number `4` into the memory at `[rsp+32]`. That fills 8 bytes. Before, the memory at `[rsp+32]` held `0x7ffd15fe9e20`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff629e6146c` and is now `0x7ff629e61475`. The instruction is 9 bytes long (`48 c7 44 24 20 04 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe60` were `20 9e fe 15 fd 7f 00 00` and are now `04 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `4`.

#### Step 7 of 13, line 50: `mov qword [rsp+40], 5`

*place 6: fifth number*

```text
(gdb) x/i $rip
=> 0x7ff629e61475 <main.main_Stack+9>:    mov    QWORD PTR [rsp+0x28],0x5
(gdb) x/8xb 0x5ffe68
0x5ffe68:    0x90    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x2                2                    * rip    0x7ff629e6147e     <main.main_Stack+18>
  rbx 0x7ff629e67040     140695241650240        r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000005
0x5ffe70:    0x00000000005ffea0    0x00007ff629e67040
(gdb) x/8xb 0x5ffe68
0x5ffe68:    0x05    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x28` and gets `0x5ffe68`. It puts the number `5` into the memory at `[rsp+40]`. That fills 8 bytes. Before, the memory at `[rsp+40]` held `0x5ffe90`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff629e61475` and is now `0x7ff629e6147e`. The instruction is 9 bytes long (`48 c7 44 24 28 05 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe68` were `90 fe 5f 00 00 00 00 00` and are now `05 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `5`.

#### Step 8 of 13, line 51: `mov qword [rsp+48], 6`

*place 7: sixth number*

```text
(gdb) x/i $rip
=> 0x7ff629e6147e <main.main_Stack+18>:    mov    QWORD PTR [rsp+0x30],0x6
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0xa0    0xfe    0x5f    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x2                2                    * rip    0x7ff629e61487     <main.main_Stack+27>
  rbx 0x7ff629e67040     140695241650240        r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000005
0x5ffe70:    0x0000000000000006    0x00007ff629e67040
(gdb) x/8xb 0x5ffe70
0x5ffe70:    0x06    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x30` and gets `0x5ffe70`. It puts the number `6` into the memory at `[rsp+48]`. That fills 8 bytes. Before, the memory at `[rsp+48]` held `0x5ffea0`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff629e6147e` and is now `0x7ff629e61487`. The instruction is 9 bytes long (`48 c7 44 24 30 06 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe70` were `a0 fe 5f 00 00 00 00 00` and are now `06 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `6`.

#### Step 9 of 13, line 52: `mov qword [rsp+56], 7`

*place 8: seventh number*

```text
(gdb) x/i $rip
=> 0x7ff629e61487 <main.main_Stack+27>:    mov    QWORD PTR [rsp+0x38],0x7
(gdb) x/8xb 0x5ffe78
0x5ffe78:    0x40    0x70    0xe6    0x29    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff629e67170     140695241650544        r8  0x2                2                    * rip    0x7ff629e61490     <main.main_Stack+36>
  rbx 0x7ff629e67040     140695241650240        r9  0x3                3                      eflags 0x202              [ IF ]
  rcx 0x7ff629e63000     140695241633792        r10 0x5a0d9a6dcf8      6188404497656          cs     0x33               51
  rdx 0x1                1                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x00007ffd15f29327
0x5ffe50:    0x00007ff629e67040    0x0000000000000001
0x5ffe60:    0x0000000000000004    0x0000000000000005
0x5ffe70:    0x0000000000000006    0x0000000000000007
(gdb) x/8xb 0x5ffe78
0x5ffe78:    0x07    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rsp` holds 6291008 (in hex `0x5ffe40`). It calculates `rsp+0x38` and gets `0x5ffe78`. It puts the number `7` into the memory at `[rsp+56]`. That fills 8 bytes. Before, the memory at `[rsp+56]` held `0x7ff629e67040`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff629e61487` and is now `0x7ff629e61490`. The instruction is 9 bytes long (`48 c7 44 24 38 07 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5ffe78` were `40 70 e6 29 f6 7f 00 00` and are now `07 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `7`.

#### Step 10 of 13, line 53: `call printf`

*show all of them*

```text
(gdb) x/i $rip
=> 0x7ff629e61490 <main.main_Stack+36>:    call   0x7ff629e625e0 <printf>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff629e61495     <main.main_Pop_Regi…
  rbx 0x7ff629e67040     140695241650240      * r9  0x2042             8258                   eflags 0x202              [ IF ]
* rcx 0x5ffd90           6290832              * r10 0x5ffa5f           6290015                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000003
0x5ffe60:    0x0000000000000004    0x0000000000000005
0x5ffe70:    0x0000000000000006    0x0000000000000007
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff629e67170` and is now `0xe`. `rcx` was `0x7ff629e63000` and is now `0x5ffd90`. `rdx` was `0x1` and is now `0x10000`. `r8` was `0x2` and is now `0x7ffffffffffffffc`. `r9` was `0x3` and is now `0x2042`. `r10` was `0x5a0d9a6dcf8` and is now `0x5ffa5f`. `r11` was `0x5ffe88` and is now `0x5ffc90`. `rip` was `0x7ff629e61490` and is now `0x7ff629e61495`. The instruction is 5 bytes long (`e8 4b 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 13, line 55: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff629e61495 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff629e61497     <main.main_Pop_Regi…
  rbx 0x7ff629e67040     140695241650240        r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x0000000000000003
0x5ffe60:    0x0000000000000004    0x0000000000000005
0x5ffe70:    0x0000000000000006    0x0000000000000007
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x7ff629e61495` and is now `0x7ff629e61497`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 13, line 56: `add rsp, 72`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff629e61497 <main.main_Pop_Registers+2>:    add    rsp,0x48
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff629e6149b     <main.main_Pop_Regi…
  rbx 0x7ff629e67040     140695241650240        r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff629e610c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff629e614a0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 + 72 = 6291080 and puts the result into `rsp`. It gives 72 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe88`. `rip` was `0x7ff629e61497` and is now `0x7ff629e6149b`. The instruction is 4 bytes long (`48 83 c4 48`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 13 of 13, line 57: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff629e6149b <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff629e610c9     <__tmainCRTStartup+…
  rbx 0x7ff629e67040     140695241650240        r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x5ffd90           6290832                r10 0x5ffa5f           6290015                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffc90           6290576                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x70ded0           7397072                es     0x2b               43
  rbp 0x7ff629e67048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x70de50           7396944                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff629e614a0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/22xb 0x7ff629e63000
0x7ff629e63000 <__data_start__>:    0x25    0x64    0x20    0x25    0x64    0x20    0x25    0x64
0x7ff629e63008 <__data_start__+8>:    0x20    0x25    0x64    0x20    0x25    0x64    0x20    0x25
0x7ff629e63010 <__data_start__+16>:    0x64    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff629e610c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff629e6149b` and is now `0x7ff629e610c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 e6 29 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `library.asm`: the source code

```nasm
;
; FILE: library.asm
;
; DESCRIPTION:
; Uses three functions of the C library.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern atoi                                                     ; turns text into a number
extern printf                                                   ; writes text on the screen
extern strlen                                                   ; counts the letters of a text
extern toupper                                                  ; makes a letter large

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name:
  db        "fightervex", 0                                     ; some text
Digits:
  db        "35", 0                                             ; a number, written as text
Text:
  db        "%d letters, number %d, letter %c", 10, 0           ; line for the results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Calls strlen, atoi and toupper, and shows what they give.
;
; @details rbx, r12 and r13 keep the results over the other calls.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  sub       rsp, 32                                             ; reserve space on the stack
.main_Length:
  lea       rcx, [Name]                                         ; load address of the text
  call      strlen                                              ; count its letters
  mov       ebx, eax                                            ; keep the result
.main_Number:
  lea       rcx, [Digits]                                       ; load address of the digits
  call      atoi                                                ; turn them into a number
  mov       r12d, eax                                           ; keep the result
.main_Letter:
  movzx     ecx, byte [Name]                                    ; load the first letter
  call      toupper                                             ; make it large
  mov       r13d, eax                                           ; keep the result
.main_Show:
  lea       rcx, [Text]                                         ; load address of the line
  mov       edx, ebx                                            ; load the length
  mov       r8d, r12d                                           ; load the number
  mov       r9d, r13d                                           ; load the letter
  call      printf                                              ; show it
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 32                                             ; release the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                                       | **What it does**                                             |
| -------- | ---------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                  | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern atoi`                                  | `atoi` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern strlen`                                | `strlen` is not in this file. The linker finds it in a library. |
| 17       | `extern toupper`                               | `toupper` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                  | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `section .data`                                | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Name:`                                        | A name for the memory that follows. In the code, `Name` is the address of its first byte, and `[Name]` is what lies there. |
| 27       | `db "fightervex", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Digits:`                                      | A name for the memory that follows. In the code, `Digits` is the address of its first byte, and `[Digits]` is what lies there. |
| 29       | `db "35", 0`                                   | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Text:`                                        | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 31       | `db "%d letters, number %d, letter %c", 10, 0` | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                        | The function `main` begins here. What it does: Calls strlen, atoi and toupper, and shows what they give. |
| 48       | `.main_Push_Registers:`                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                                     | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r12`                                     | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r13`                                     | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `sub rsp, 32`                                  | It makes `rsp` 32 smaller. That takes 32 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 53       | `.main_Length:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Length`. |
| 54       | `lea rcx, [Name]`                              | It works out the address of `Name` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `call strlen`                                  | It calls the function `strlen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `strlen`. When `strlen` is done, its `ret` comes back to the next line. What `strlen` does: counts the letters of a text. |
| 56       | `mov ebx, eax`                                 | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 57       | `.main_Number:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Number`. |
| 58       | `lea rcx, [Digits]`                            | It works out the address of `Digits` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `call atoi`                                    | It calls the function `atoi`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `atoi`. When `atoi` is done, its `ret` comes back to the next line. What `atoi` does: turns text into a number. |
| 60       | `mov r12d, eax`                                | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 61       | `.main_Letter:`                                | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Letter`. |
| 62       | `movzx ecx, byte [Name]`                       | It copies the number in memory at the place that is called `Name` (1 byte) into the larger register `ecx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 63       | `call toupper`                                 | It calls the function `toupper`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `toupper`. When `toupper` is done, its `ret` comes back to the next line. What `toupper` does: makes a letter large. |
| 64       | `mov r13d, eax`                                | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 65       | `.main_Show:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 66       | `lea rcx, [Text]`                              | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `mov edx, ebx`                                 | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 68       | `mov r8d, r12d`                                | It copies the number in `r12d` into `r8d`. `r12d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 69       | `mov r9d, r13d`                                | It copies the number in `r13d` into `r9d`. `r13d` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 70       | `call printf`                                  | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 71       | `.main_Pop_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 72       | `xor eax, eax`                                 | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 73       | `add rsp, 32`                                  | It adds 32 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 74       | `pop r13`                                      | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `pop r12`                                      | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `pop rbx`                                      | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 77       | `ret`                                          | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `library` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK039
PS> nasm -f win64 library.asm
PS> gcc library.obj -o library.exe
PS> gdb -q .\library.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff724001450 in main ()
(gdb) x/i $rip
=> 0x7ff724001450 <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 39 library
```

#### Step 1 of 24, line 49: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff724001450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff724007170     140699437658480        r8  0x6f71e0           7303648              * rip    0x7ff724001451     <main+1>
  rbx 0x7ff724007040     140699437658176        r9  0x6f36f8           7288568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
  rdx 0x6edef0           7266032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7240014b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff724007040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff724001450` and is now `0x7ff724001451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 00 24 f7 7f 00 00`. As a number that is `0x7ff724007040`.

#### Step 2 of 24, line 50: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff724001451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff724007170     140699437658480        r8  0x6f71e0           7303648              * rip    0x7ff724001453     <main+3>
  rbx 0x7ff724007040     140699437658176        r9  0x6f36f8           7288568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
  rdx 0x6edef0           7266032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff724007040
0x5ffe88:    0x00007ff7240010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7240014b0    0x00000000005ffedc
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff724001451` and is now `0x7ff724001453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 24, line 51: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff724001453 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff724007170     140699437658480        r8  0x6f71e0           7303648              * rip    0x7ff724001455     <main+5>
  rbx 0x7ff724007040     140699437658176        r9  0x6f36f8           7288568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
  rdx 0x6edef0           7266032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7240014b0
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7266032 (in hex `0x6edef0`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff724001453` and is now `0x7ff724001455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `f0 de 6e 00 00 00 00 00`. As a number that is 7266032 (in hex `0x6edef0`).

#### Step 4 of 24, line 52: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff724001455 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff724007170     140699437658480        r8  0x6f71e0           7303648              * rip    0x7ff724001459     <main.main_Length>
  rbx 0x7ff724007040     140699437658176        r9  0x6f36f8           7288568                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
  rdx 0x6edef0           7266032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff724007040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff724001455` and is now `0x7ff724001459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 24, line 54: `lea rcx, [Name]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x7ff724001459 <main.main_Length>:    lea    rcx,[rip+0x1ba0]        # 0x7ff724003000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff724007170     140699437658480        r8  0x6f71e0           7303648              * rip    0x7ff724001460     <main.main_Length+7>
  rbx 0x7ff724007040     140699437658176        r9  0x6f36f8           7288568                eflags 0x206              [ PF IF ]
* rcx 0x7ff724003000     140699437641728        r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
  rdx 0x6edef0           7266032                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff724007040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff724003000` goes into `rcx`. This is the address of `Name`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff724003000`. `rip` was `0x7ff724001459` and is now `0x7ff724001460`. The instruction is 7 bytes long (`48 8d 0d a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 24, line 55: `call strlen`

*count its letters*

```text
(gdb) x/i $rip
=> 0x7ff724001460 <main.main_Length+7>:    call   0x7ff724002760 <strlen>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                   * r8  0x7efefefefefefeff 9151031864016699135  * rip    0x7ff724001465     <main.main_Length+1…
  rbx 0x7ff724007040     140699437658176      * r9  0xe323ff3431ff7764 -2079538003272829084 * eflags 0x246              [ PF ZF IF ]
* rcx 0xffff8008dbffd000 -140699437641728       r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
* rdx 0x642500353300     110110080054016      * r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff724007040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `strlen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff724007170` and is now `0xa`. `rcx` was `0x7ff724003000` and is now `0xffff8008dbffd000`. `rdx` was `0x6edef0` and is now `0x642500353300`. `r8` was `0x6f71e0` and is now `0x7efefefefefefeff`. `r9` was `0x6f36f8` and is now `0xe323ff3431ff7764`. `r11` was `0x5ffe88` and is now `0x8101010101010100`. `rip` was `0x7ff724001460` and is now `0x7ff724001465`. The instruction is 5 bytes long (`e8 fb 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 24, line 56: `mov ebx, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x7ff724001465 <main.main_Length+12>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7efefefefefefeff 9151031864016699135  * rip    0x7ff724001467     <main.main_Number>
* rbx 0xa                10                     r9  0xe323ff3431ff7764 -2079538003272829084   eflags 0x246              [ PF ZF IF ]
  rcx 0xffff8008dbffd000 -140699437641728       r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
  rdx 0x642500353300     110110080054016        r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff724007040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 10 (in hex `0xa`). Before, `ebx` held `0x24007040`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff724007040` and is now `0xa`. `rip` was `0x7ff724001465` and is now `0x7ff724001467`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 24, line 58: `lea rcx, [Digits]`

*load address of the digits*

```text
(gdb) x/i $rip
=> 0x7ff724001467 <main.main_Number>:    lea    rcx,[rip+0x1b9d]        # 0x7ff72400300b <Digits>
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7efefefefefefeff 9151031864016699135  * rip    0x7ff72400146e     <main.main_Number+7>
  rbx 0xa                10                     r9  0xe323ff3431ff7764 -2079538003272829084   eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff72400300b     140699437641739        r10 0xa3a72e5080a5     179938431893669        cs     0x33               51
  rdx 0x642500353300     110110080054016        r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff724007040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72400300b` goes into `rcx`. This is the address of `Digits`.
- **Registers:**  `rcx` was `0xffff8008dbffd000` and is now `0x7ff72400300b`. `rip` was `0x7ff724001467` and is now `0x7ff72400146e`. The instruction is 7 bytes long (`48 8d 0d 9d 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 24, line 59: `call atoi`

*turn them into a number*

```text
(gdb) x/i $rip
=> 0x7ff72400146e <main.main_Number+7>:    call   0x7ff724002870 <atoi>
(gdb) nexti
(gdb) info registers
* rax 0x23               35                   * r8  0x23               35                   * rip    0x7ff724001473     <main.main_Number+1…
  rbx 0xa                10                   * r9  0x7ff72400300d     140699437641741      * eflags 0x202              [ IF ]
* rcx 0x5ffe00           6290944              * r10 0x19999999         429496729              cs     0x33               51
* rdx 0x0                0                      r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `atoi`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 35 (in hex `0x23`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xa` and is now `0x23`. `rcx` was `0x7ff72400300b` and is now `0x5ffe00`. `rdx` was `0x642500353300` and is now `0x0`. `r8` was `0x7efefefefefefeff` and is now `0x23`. `r9` was `0xe323ff3431ff7764` and is now `0x7ff72400300d`. `r10` was `0xa3a72e5080a5` and is now `0x19999999`. `rip` was `0x7ff72400146e` and is now `0x7ff724001473`. The instruction is 5 bytes long (`e8 fd 13 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 24, line 60: `mov r12d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x7ff724001473 <main.main_Number+12>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x23               35                   * rip    0x7ff724001476     <main.main_Letter>
  rbx 0xa                10                     r9  0x7ff72400300d     140699437641741        eflags 0x202              [ IF ]
  rcx 0x5ffe00           6290944                r10 0x19999999         429496729              cs     0x33               51
  rdx 0x0                0                      r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                    * r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 35 (in hex `0x23`). Before, `r12d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0x23`. `rip` was `0x7ff724001473` and is now `0x7ff724001476`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 24, line 62: `movzx ecx, byte [Name]`

*load the first letter*

```text
(gdb) x/i $rip
=> 0x7ff724001476 <main.main_Letter>:    movzx  ecx,BYTE PTR [rip+0x1b83]        # 0x7ff724003000 <__data_start__>
(gdb) x/1xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r8  0x23               35                   * rip    0x7ff72400147d     <main.main_Letter+7>
  rbx 0xa                10                     r9  0x7ff72400300d     140699437641741        eflags 0x202              [ IF ]
* rcx 0x66               102                    r10 0x19999999         429496729              cs     0x33               51
  rdx 0x0                0                      r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/1xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff724003000`. That is the place that we call `Name`. It takes the small number 102 (in hex `0x66`) from the memory at `[Name]` (1 byte) and puts it into the larger `ecx` (4 bytes). The new upper bits are filled with 0. The result is 102 (in hex `0x66`).
- **Registers:**  `rcx` was `0x5ffe00` and is now `0x66`. `rip` was `0x7ff724001476` and is now `0x7ff72400147d`. The instruction is 7 bytes long (`0f b6 0d 83 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff724003000` (`Name`): `66`. The lowest byte stands first. Reading does not change them.

#### Step 12 of 24, line 63: `call toupper`

*make it large*

```text
(gdb) x/i $rip
=> 0x7ff72400147d <main.main_Letter+7>:    call   0x7ff724002770 <toupper>
(gdb) nexti
(gdb) info registers
* rax 0x46               70                     r8  0x23               35                   * rip    0x7ff724001482     <main.main_Letter+1…
  rbx 0xa                10                     r9  0x7ff72400300d     140699437641741        eflags 0x202              [ IF ]
  rcx 0x66               102                    r10 0x19999999         429496729              cs     0x33               51
  rdx 0x0                0                      r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `toupper`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 70 (in hex `0x46`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x23` and is now `0x46`. `rip` was `0x7ff72400147d` and is now `0x7ff724001482`. The instruction is 5 bytes long (`e8 ee 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 24, line 64: `mov r13d, eax`

*keep the result*

```text
(gdb) x/i $rip
=> 0x7ff724001482 <main.main_Letter+12>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x23               35                   * rip    0x7ff724001485     <main.main_Show>
  rbx 0xa                10                     r9  0x7ff72400300d     140699437641741        eflags 0x202              [ IF ]
  rcx 0x66               102                    r10 0x19999999         429496729              cs     0x33               51
  rdx 0x0                0                      r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                   * r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is 70 (in hex `0x46`). Before, `r13d` held `0x6edef0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x6edef0` and is now `0x46`. `rip` was `0x7ff724001482` and is now `0x7ff724001485`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 24, line 66: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff724001485 <main.main_Show>:    lea    rcx,[rip+0x1b82]        # 0x7ff72400300e <Text>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x23               35                   * rip    0x7ff72400148c     <main.main_Show+7>
  rbx 0xa                10                     r9  0x7ff72400300d     140699437641741        eflags 0x202              [ IF ]
* rcx 0x7ff72400300e     140699437641742        r10 0x19999999         429496729              cs     0x33               51
  rdx 0x0                0                      r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff72400300e` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x66` and is now `0x7ff72400300e`. `rip` was `0x7ff724001485` and is now `0x7ff72400148c`. The instruction is 7 bytes long (`48 8d 0d 82 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 24, line 67: `mov edx, ebx`

*load the length*

```text
(gdb) x/i $rip
=> 0x7ff72400148c <main.main_Show+7>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x23               35                   * rip    0x7ff72400148e     <main.main_Show+9>
  rbx 0xa                10                     r9  0x7ff72400300d     140699437641741        eflags 0x202              [ IF ]
  rcx 0x7ff72400300e     140699437641742        r10 0x19999999         429496729              cs     0x33               51
* rdx 0xa                10                     r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 10 (in hex `0xa`). Before, `edx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xa`. `rip` was `0x7ff72400148c` and is now `0x7ff72400148e`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 24, line 68: `mov r8d, r12d`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff72400148e <main.main_Show+9>:    mov    r8d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x23               35                   * rip    0x7ff724001491     <main.main_Show+12>
  rbx 0xa                10                     r9  0x7ff72400300d     140699437641741        eflags 0x202              [ IF ]
  rcx 0x7ff72400300e     140699437641742        r10 0x19999999         429496729              cs     0x33               51
  rdx 0xa                10                     r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `r8d`. The number is 35 (in hex `0x23`). The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff72400148e` and is now `0x7ff724001491`. The instruction is 3 bytes long (`45 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 24, line 69: `mov r9d, r13d`

*load the letter*

```text
(gdb) x/i $rip
=> 0x7ff724001491 <main.main_Show+12>:    mov    r9d,r13d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r8  0x23               35                   * rip    0x7ff724001494     <main.main_Show+15>
  rbx 0xa                10                   * r9  0x46               70                     eflags 0x202              [ IF ]
  rcx 0x7ff72400300e     140699437641742        r10 0x19999999         429496729              cs     0x33               51
  rdx 0xa                10                     r11 0x8101010101010100 -9151031864016699136   ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `r9d`. The number is 70 (in hex `0x46`). Before, `r9d` held `0x2400300d`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x7ff72400300d` and is now `0x46`. `rip` was `0x7ff724001491` and is now `0x7ff724001494`. The instruction is 3 bytes long (`45 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 24, line 70: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff724001494 <main.main_Show+15>:    call   0x7ff724002600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff724001499     <main.main_Pop_Regi…
  rbx 0xa                10                   * r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ff870           6289520                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x000000000000000a
0x5ffe60:    0x0000000000000023    0x0000000000000046
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x46` and is now `0x20`. `rcx` was `0x7ff72400300e` and is now `0x5ffda0`. `rdx` was `0xa` and is now `0x10000`. `r8` was `0x23` and is now `0x7ffffffffffffffc`. `r9` was `0x46` and is now `0x2042`. `r10` was `0x19999999` and is now `0x5ff870`. `r11` was `0x8101010101010100` and is now `0x5ffca0`. `rip` was `0x7ff724001494` and is now `0x7ff724001499`. The instruction is 5 bytes long (`e8 67 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 24, line 72: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff724001499 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72400149b     <main.main_Pop_Regi…
  rbx 0xa                10                     r9  0x2042             8258                 * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x000000000000000a    0x000000000000000a
0x5ffe60:    0x0000000000000023    0x0000000000000046
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x7ff724001499` and is now `0x7ff72400149b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 24, line 73: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff72400149b <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff72400149f     <main.main_Pop_Regi…
  rbx 0xa                10                     r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                     r13 0x46               70                     es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x00000000006edef0    0x0000000000000001
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7240014b0
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff72400149b` and is now `0x7ff72400149f`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 24, line 74: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff72400149f <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7240014a1     <main.main_Pop_Regi…
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x23               35                     ds     0x2b               43
  rdi 0x40               64                   * r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff724007040
0x5ffe88:    0x00007ff7240010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7240014b0    0x00000000005ffedc
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7266032 (in hex `0x6edef0`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x46` and is now `0x6edef0`. `rip` was `0x7ff72400149f` and is now `0x7ff7240014a1`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `f0 de 6e 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 24, line 75: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7240014a1 <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7240014a3     <main.main_Pop_Regi…
  rbx 0xa                10                     r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff724007040    0x00007ff7240010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7240014b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0x23` and is now `0x1`. `rip` was `0x7ff7240014a1` and is now `0x7ff7240014a3`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 24, line 76: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff7240014a3 <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7240014a4     <main.main_Pop_Regi…
* rbx 0x7ff724007040     140699437658176        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff7240010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff7240014b0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff724007040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0xa` and is now `0x7ff724007040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff7240014a3` and is now `0x7ff7240014a4`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 00 24 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 24, line 77: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff7240014a4 <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff7240010c9     <__tmainCRTStartup+…
  rbx 0x7ff724007040     140699437658176        r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ff870           6289520                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x40               64                     r13 0x6edef0           7266032                es     0x2b               43
  rbp 0x7ff724007048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6ede70           7265904                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff7240014b0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
(gdb) x/48xb 0x7ff724003000
0x7ff724003000 <__data_start__>:    0x66    0x69    0x67    0x68    0x74    0x65    0x72    0x76
0x7ff724003008 <__data_start__+8>:    0x65    0x78    0x00    0x33    0x35    0x00    0x25    0x64
0x7ff724003010 <Text+2>:    0x20    0x6c    0x65    0x74    0x74    0x65    0x72    0x73
0x7ff724003018 <Text+10>:    0x2c    0x20    0x6e    0x75    0x6d    0x62    0x65    0x72
0x7ff724003020 <Text+18>:    0x20    0x25    0x64    0x2c    0x20    0x6c    0x65    0x74
0x7ff724003028 <Text+26>:    0x74    0x65    0x72    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff7240010c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff7240014a4` and is now `0x7ff7240010c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 00 24 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 2 to 13 of the 13 steps of `many`.** You find all of them in the extra book [27-convention.pdf](../textbook/steps/27-convention.pdf).

---

## More Programs

The extra book [27-convention.pdf](../textbook/steps/27-convention.pdf) shows the steps of the other programs of this chapter, too: `box` (32), `broken` (10), `digit` (16), `five` (15), `fixed` (10), `order` (9).

[Back to Week 39](WEEK039.md)
