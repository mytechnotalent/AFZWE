# Week 82a: Every Line and Every Step in GDB

This is the second notebook of [Week 82](WEEK082.md), *Walls: Three Pieces and Doors That Need No Code*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 81a](../WEEK081/WEEK081a.md) has stopped. There you also find the source code of `door`, and the way into `gdb`.

#### Step 46 of 98, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714b5 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714b7     <main.main_Next+7>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb714b5` and is now `0x7ff75eb714b7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 98, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff75eb714b7 <main.main_Next+7>:    je     0x7ff75eb715c6 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714bd     <main.main_Next+13>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff75eb714b7` and is now `0x7ff75eb714bd`. The instruction is 6 bytes long (`0f 84 09 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 98, line 106: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff75eb714bd <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714c2     <main.main_Next+18>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff75eb714bd` and is now `0x7ff75eb714c2`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 98, line 107: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714c2 <main.main_Next+18>:    call   0x7ff75eb716a4 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714c7     <main.main_Next+23>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                    * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff75ec8b08c`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff75eb714c2` and is now `0x7ff75eb714c7`. The instruction is 5 bytes long (`e8 dd 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 98, line 108: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714c7 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714c9     <main.main_Next+25>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb714c7` and is now `0x7ff75eb714c9`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 98, line 109: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb714c9 <main.main_Next+25>:    je     0x7ff75eb714ef <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714ef     <main.main_Right>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff75eb714c9` and is now `0x7ff75eb714ef`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 98, line 116: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff75eb714ef <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714f4     <main.main_Right+5>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff75eb714ef` and is now `0x7ff75eb714f4`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 98, line 117: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714f4 <main.main_Right+5>:    call   0x7ff75eb716a4 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714f9     <main.main_Right+10>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff75eb714f4` and is now `0x7ff75eb714f9`. The instruction is 5 bytes long (`e8 ab 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 98, line 118: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff75eb714f9 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714fb     <main.main_Right+12>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb714f9` and is now `0x7ff75eb714fb`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 98, line 119: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb714fb <main.main_Right+12>:    je     0x7ff75eb71521 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71521     <main.main_Fly>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff75eb714fb` and is now `0x7ff75eb71521`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 98, line 126: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff75eb71521 <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71526     <main.main_Fly+5>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff75eb71521` and is now `0x7ff75eb71526`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 98, line 127: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff75eb71526 <main.main_Fly+5>:    call   0x7ff75eb716a4 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7152b     <main.main_Fly+10>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff75eb71526` and is now `0x7ff75eb7152b`. The instruction is 5 bytes long (`e8 79 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 98, line 128: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff75eb7152b <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7152d     <main.main_Fly+12>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff75eb7152b` and is now `0x7ff75eb7152d`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 98, line 129: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb7152d <main.main_Fly+12>:    je     0x7ff75eb71577 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71577     <main.main_World>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff75eb7152d` and is now `0x7ff75eb71577`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 98, line 141: `mov r10, [Sector_List+List.items]`

*load address of the rooms*

```text
(gdb) x/i $rip
=> 0x7ff75eb71577 <main.main_World>:    mov    r10,QWORD PTR [rip+0x11cd7a]        # 0x7ff75ec8e2f8 <Sector_List+16>
(gdb) x/8xb 0x7ff75ec8e2f8
0x7ff75ec8e2f8 <Sector_List+16>:    0x10    0x12    0x9d    0x0a    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7157e     <main.main_World+7>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                  * r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/8xb 0x7ff75ec8e2f8
0x7ff75ec8e2f8 <Sector_List+16>:    0x10    0x12    0x9d    0x0a    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8e2f8`. It copies 8 bytes from the memory at `[Sector_List+List.items]` into `r10`. The number is 178065936 (in hex `0xa9d1210`). Before, `r10` held `0x7ff75ec8b08c`. That old number is gone now. The memory at `[Sector_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x7ff75ec8b08c` and is now `0xa9d1210`. `rip` was `0x7ff75eb71577` and is now `0x7ff75eb7157e`. The instruction is 7 bytes long (`4c 8b 15 7a cd 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8e2f8`: `10 12 9d 0a 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 178065936 (in hex `0xa9d1210`).

#### Step 61 of 98, line 142: `movss xmm0, [Door_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x7ff75eb7157e <main.main_World+7>:    movss  xmm0,DWORD PTR [rip+0x119ad9]        # 0x7ff75ec8b05f <Door_Speed>
(gdb) x/4xb 0x7ff75ec8b05f
0x7ff75ec8b05f <Door_Speed>:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71586     <main.main_World+15>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ec8b05f
0x7ff75ec8b05f <Door_Speed>:    0x00    0x00    0x20    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b05f`. That is the place that we call `Door_Speed`. It copies one float, 4 bytes, from the memory at `[Door_Speed]` into `xmm0`. The number is 40. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb7157e` and is now `0x7ff75eb71586`. The instruction is 8 bytes long (`f3 0f 10 05 d9 9a 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b05f` (`Door_Speed`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 62 of 98, line 143: `mulss xmm0, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb71586 <main.main_World+15>:    mulss  xmm0,DWORD PTR [rip+0x317a82]        # 0x7ff75ee89010 <Step>
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7158e     <main.main_World+23>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3f2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3f2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3f2aaaab, 0x0}, uint128 = 0x3f2aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee89010`. It calculates with the lowest float of each register: 40 × 0.01666667 = 0.6666667. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71586` and is now `0x7ff75eb7158e`. The instruction is 8 bytes long (`f3 0f 59 05 82 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee89010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 63 of 98, line 144: `addss xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]`

*add the height*

```text
(gdb) x/i $rip
=> 0x7ff75eb7158e <main.main_World+23>:    addss  xmm0,DWORD PTR [r10+0xac]
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0xab    0xaa    0x2a    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71597     <main.main_World+32>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0xab    0xaa    0x2a    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3faaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3faaaaab, 0x0}, uint128 = 0x3faaaaab}
```

- **What:** First the processor works out the address. `r10` holds 178065936 (in hex `0xa9d1210`). It calculates `r10+0xac` and gets `0xa9d12bc`. It calculates with the lowest float of each register: 0.6666667 + 0.6666667 = 1.333333. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb7158e` and is now `0x7ff75eb71597`. The instruction is 9 bytes long (`f3 41 0f 58 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0xa9d12bc`: `ab aa 2a 3f`. The lowest byte stands first. Reading does not change them. As a float that is 0.6666667.

#### Step 64 of 98, line 145: `minss xmm0, [Highest]`

*no higher than that*

```text
(gdb) x/i $rip
=> 0x7ff75eb71597 <main.main_World+32>:    minss  xmm0,DWORD PTR [rip+0x119abc]        # 0x7ff75ec8b05b <Highest>
(gdb) x/4xb 0x7ff75ec8b05b
0x7ff75ec8b05b <Highest>:    0x00    0x00    0xf0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7159f     <main.main_World+40>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ec8b05b
0x7ff75ec8b05b <Highest>:    0x00    0x00    0xf0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3faaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3faaaaab, 0x0}, uint128 = 0x3faaaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b05b`. That is the place that we call `Highest`. It compares 1.333333 and 120, and keeps the smaller one: 1.333333.
- **Registers:**  `rip` was `0x7ff75eb71597` and is now `0x7ff75eb7159f`. The instruction is 8 bytes long (`f3 0f 5d 05 bc 9a 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b05b` (`Highest`): `00 00 f0 42`. The lowest byte stands first. Reading does not change them. As a float that is 120.

#### Step 65 of 98, line 146: `movss [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff75eb7159f <main.main_World+40>:    movss  DWORD PTR [r10+0xac],xmm0
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0xab    0xaa    0x2a    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb715a8     <main.main_World+49>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0xa9d12bc
0xa9d12bc:    0xab    0xaa    0xaa    0x3f
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3faaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3faa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3faaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3faaaaab, 0x0}, uint128 = 0x3faaaaab}
```

- **What:** First the processor works out the address. `r10` holds 178065936 (in hex `0xa9d1210`). It calculates `r10+0xac` and gets `0xa9d12bc`. It copies one float, 4 bytes, from `xmm0` into the memory at `[r10+DOOR_ROOM*Sector_size+Sector.ceiling]`. The number is 1.333333.
- **Registers:**  `rip` was `0x7ff75eb7159f` and is now `0x7ff75eb715a8`. The instruction is 9 bytes long (`f3 41 0f 11 82 ac 00 00 00`), so the next one begins 9 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0xa9d12bc` were `ab aa 2a 3f` and are now `ab aa aa 3f`. The lowest byte stands first. As a float that is 1.333333.

#### Step 66 of 98, line 147: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff75eb715a8 <main.main_World+49>:    call   0x7ff75eb745e0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb715ad     <main.main_World+54>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0xa9d1210          178065936              cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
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
- **Registers:**  `rip` was `0x7ff75eb715a8` and is now `0x7ff75eb715ad`. The instruction is 5 bytes long (`e8 33 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 98, line 148: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff75eb715ad <main.main_World+54>:    call   0x7ff75eb749e2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9588fc0          156798912            * rip    0x7ff75eb715b2     <main.main_World+59>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9589080          156799104              r10 0xa9d1210          178065936              cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_double = {0x0, 0xc2b3335d3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x5d, 0x33, 0xb3, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x335d, 0xc2b3}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2b3335d}, v2_int64 = {0x0, 0xc2b3335d3fccccfd}, uint128 = 0xc2b3335d3fccccfd0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_double = {0x3f80003c, 0xc39a004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x9a, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc39a}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc39a0046}, v2_int64 = {0x3f80003c, 0xc39a004600000000}, uint128 = 0xc39a004600000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_double = {0x3f80003c, 0xc396004600000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x0, 0x96, 0xc3}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x46, 0xc396}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc3960046}, v2_int64 = {0x3f80003c, 0xc396004600000000}, uint128 = 0xc396004600000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x109` and is now `0x9589080`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9588fc0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff75eb715ad` and is now `0x7ff75eb715b2`. The instruction is 5 bytes long (`e8 30 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 98, line 149: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff75eb715b2 <main.main_World+59>:    call   0x7ff75eb750a7 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff75eefb048     140700426416200      * r8  0x961e8f0          157411568            * rip    0x7ff75eb715b7     <main.main_World+64>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x961e8f0          157411568            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x96a4fe0          157962208              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_double = {0xbf7f0d7a, 0x0}, v16_int8 = {0x7a, 0xd, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xd7a, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f0d7a, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f0d7a, 0x0}, uint128 = 0xbf7f0d7a}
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
- **Registers:**  `rax` was `0x0` and is now `0x7ff75eefb048`. `rcx` was `0x9589080` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9588fc0` and is now `0x961e8f0`. `r9` was `0x0` and is now `0x961e8f0`. `r10` was `0xa9d1210` and is now `0x96a4fe0`. `rip` was `0x7ff75eb715b2` and is now `0x7ff75eb715b7`. The instruction is 5 bytes long (`e8 f0 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 98, line 150: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff75eb715b7 <main.main_World+64>:    call   0x7ff75eb74a2e <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9584b00          156781312            * rip    0x7ff75eb715bc     <main.main_World+69>
  rbx 0x7ff75ef03490     140700426450064      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x9585d10          156785936            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_double = {0x3f80003c3f80003c, 0x0}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x3c, 0x3f80, 0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80003c, 0x3f80003c, 0x0, 0x0}, v2_int64 = {0x3f80003c3f80003c, 0x0}, uint128 = 0x3f80003c3f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_double = {0x3fccccfd00000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0xccfd, 0x3fcc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3fccccfd, 0x0, 0x0}, v2_int64 = {0x3fccccfd00000000, 0x0}, uint128 = 0x3fccccfd00000000}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff75eefb048` and is now `0x0`. `rcx` was `0xff` and is now `0x9585d10`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x961e8f0` and is now `0x9584b00`. `r9` was `0x961e8f0` and is now `0x0`. `r10` was `0x96a4fe0` and is now `0x4`. `r11` was `0x0` and is now `0x5ff9e0`. `rip` was `0x7ff75eb715b7` and is now `0x7ff75eb715bc`. The instruction is 5 bytes long (`e8 72 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 98, line 151: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff75eb715bc <main.main_World+69>:    call   0x7ff75eb738d4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff75eb715c1     <main.main_World+74>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x6de240           7201344              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x2c3800           2897920                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe640, 0x74b9, 0x4c82, 0x3ffc, 0xe640, 0x74b9, 0x4c82, 0x3ffc}, v8_half = {0xe640, 0x74b9, 0x4c82, 0x3ffc, 0xe640, 0x74b9, 0x4c82, 0x3ffc}, v4_float = {0x74b9e640, 0x3ffc4c82, 0x74b9e640, 0x3ffc4c82}, v2_double = {0x3ffc4c8274b9e640, 0x3ffc4c8274b9e640}, v16_int8 = {0x40, 0xe6, 0xb9, 0x74, 0x82, 0x4c, 0xfc, 0x3f, 0x40, 0xe6, 0xb9, 0x74, 0x82, 0x4c, 0xfc, 0x3f}, v8_int16 = {0xe640, 0x74b9, 0x4c82, 0x3ffc, 0xe640, 0x74b9, 0x4c82, 0x3ffc}, v4_int32 = {0x74b9e640, 0x3ffc4c82, 0x74b9e640, 0x3ffc4c82}, v2_int64 = {0x3ffc4c8274b9e640, 0x3ffc4c8274b9e640}, uint128 = 0x3ffc4c8274b9e6403ffc4c8274b9e640}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9b30, 0xef11, 0xdc4a, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9b30, 0xef11, 0xdc4a, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xef119b30, 0x3fc7dc4a, 0x0, 0x0}, v2_double = {0x3fc7dc4aef119b30, 0x0}, v16_int8 = {0x30, 0x9b, 0x11, 0xef, 0x4a, 0xdc, 0xc7, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x9b30, 0xef11, 0xdc4a, 0x3fc7, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xef119b30, 0x3fc7dc4a, 0x0, 0x0}, v2_int64 = {0x3fc7dc4aef119b30, 0x0}, uint128 = 0x3fc7dc4aef119b30}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9585d10` and is now `0x6de240`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9584b00` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x5ff9e0` and is now `0x2c3800`. `rip` was `0x7ff75eb715bc` and is now `0x7ff75eb715c1`. The instruction is 5 bytes long (`e8 13 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 98, line 152: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb715c1 <main.main_World+74>:    jmp    0x7ff75eb714b0 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff75eb714b0     <main.main_Next>
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x6de240           7201344                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x2c3800           2897920                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff75eb715c1` and is now `0x7ff75eb714b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```powershell
(gdb) tbreak *main+103
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+374
(gdb) continue
```

#### Step 72 of 98, line 154: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff75eb715c6 <main.main_Close>:    call   0x7ff75eb738e2 <Close_Screen>
(gdb) nexti
[Thread 26152.0x5570 exited with code 0]
[Thread 26152.0x6a50 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb715cb     <main.main_Pop_Regi…
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff75eca4aa3     140700423965347        cs     0x33               51
* rdx 0x7ff75eca4aa3     140700423965347      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x6de240` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff75eca4aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x65` and is now `0x7ff75eca4aa3`. `r11` was `0x2c3800` and is now `0x246`. `rip` was `0x7ff75eb715c6` and is now `0x7ff75eb715cb`. The instruction is 5 bytes long (`e8 17 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 98, line 156: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff75eb715cb <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb715cd     <main.main_Pop_Regi…
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff75eca4aa3     140700423965347        cs     0x33               51
  rdx 0x7ff75eca4aa3     140700423965347        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff75eb715cb` and is now `0x7ff75eb715cd`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 98, line 157: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff75eb715cd <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb715d1     <main.main_Pop_Regi…
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff75eca4aa3     140700423965347        cs     0x33               51
  rdx 0x7ff75eca4aa3     140700423965347        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff75eb710c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff75ec88200    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff75eb715cd` and is now `0x7ff75eb715d1`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 75 of 98, line 158: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff75eb715d1 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb710c9     <__tmainCRTStartup+…
  rbx 0x7ff75ef03490     140700426450064        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff75eca4aa3     140700423965347        cs     0x33               51
  rdx 0x7ff75eca4aa3     140700423965347        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff75ec88200
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff75eb710c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff75eb715d1` and is now `0x7ff75eb710c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 b7 5e f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+121
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 76 of 98, line 109: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb714c9 <main.main_Next+25>:    je     0x7ff75eb714ef <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714cb     <main.main_Next+27>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7e8dd0           8293840                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7e8960           8292704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff75eb714c9` and is now `0x7ff75eb714cb`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 98, line 110: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff75eb714cb <main.main_Next+27>:    movss  xmm0,DWORD PTR [rip+0x119b80]        # 0x7ff75ec8b053 <Turn_Speed>
(gdb) x/4xb 0x7ff75ec8b053
0x7ff75ec8b053 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714d3     <main.main_Next+35>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7e8dd0           8293840                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7e8960           8292704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ec8b053
0x7ff75ec8b053 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b053`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb714cb` and is now `0x7ff75eb714d3`. The instruction is 8 bytes long (`f3 0f 10 05 80 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b053` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 78 of 98, line 111: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb714d3 <main.main_Next+35>:    mulss  xmm0,DWORD PTR [rip+0x317b35]        # 0x7ff75ee89010 <Step>
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714db     <main.main_Next+43>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7e8dd0           8293840                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7e8960           8292704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee89010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb714d3` and is now `0x7ff75eb714db`. The instruction is 8 bytes long (`f3 0f 59 05 35 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee89010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 79 of 98, line 112: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff75eb714db <main.main_Next+43>:    movss  xmm1,DWORD PTR [rip+0x324e15]        # 0x7ff75ee962f8 <Eye_Angle>
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714e3     <main.main_Next+51>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7e8dd0           8293840                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7e8960           8292704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb714db` and is now `0x7ff75eb714e3`. The instruction is 8 bytes long (`f3 0f 10 0d 15 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee962f8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 80 of 98, line 113: `addss xmm1, xmm0`

*turn to the left*

```text
(gdb) x/i $rip
=> 0x7ff75eb714e3 <main.main_Next+51>:    addss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714e7     <main.main_Next+55>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7e8dd0           8293840                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7e8960           8292704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** It calculates with the lowest float of each register: 0 + 1.5 = 1.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb714e3` and is now `0x7ff75eb714e7`. The instruction is 4 bytes long (`f3 0f 58 c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 98, line 114: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff75eb714e7 <main.main_Next+55>:    movss  DWORD PTR [rip+0x324e09],xmm1        # 0x7ff75ee962f8 <Eye_Angle>
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714ef     <main.main_Right>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x7e8dd0           8293840                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7e8960           8292704                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x01    0x00    0xc0    0x3f
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 1.5.
- **Registers:**  `rip` was `0x7ff75eb714e7` and is now `0x7ff75eb714ef`. The instruction is 8 bytes long (`f3 0f 11 0d 09 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff75ee962f8` were `00 00 00 00` and are now `01 00 c0 3f`. The lowest byte stands first. As a float that is 1.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+171
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 82 of 98, line 119: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb714fb <main.main_Right+12>:    je     0x7ff75eb71521 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb714fd     <main.main_Right+14>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758dd0           7704016                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x758960           7702880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff75eb714fb` and is now `0x7ff75eb714fd`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 98, line 120: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff75eb714fd <main.main_Right+14>:    movss  xmm0,DWORD PTR [rip+0x119b4e]        # 0x7ff75ec8b053 <Turn_Speed>
(gdb) x/4xb 0x7ff75ec8b053
0x7ff75ec8b053 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71505     <main.main_Right+22>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758dd0           7704016                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x758960           7702880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ec8b053
0x7ff75ec8b053 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b053`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb714fd` and is now `0x7ff75eb71505`. The instruction is 8 bytes long (`f3 0f 10 05 4e 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b053` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 84 of 98, line 121: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb71505 <main.main_Right+22>:    mulss  xmm0,DWORD PTR [rip+0x317b03]        # 0x7ff75ee89010 <Step>
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7150d     <main.main_Right+30>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758dd0           7704016                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x758960           7702880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee89010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71505` and is now `0x7ff75eb7150d`. The instruction is 8 bytes long (`f3 0f 59 05 03 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee89010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 85 of 98, line 122: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff75eb7150d <main.main_Right+30>:    movss  xmm1,DWORD PTR [rip+0x324de3]        # 0x7ff75ee962f8 <Eye_Angle>
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71515     <main.main_Right+38>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758dd0           7704016                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x758960           7702880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb7150d` and is now `0x7ff75eb71515`. The instruction is 8 bytes long (`f3 0f 10 0d e3 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee962f8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 86 of 98, line 123: `subss xmm1, xmm0`

*turn to the right*

```text
(gdb) x/i $rip
=> 0x7ff75eb71515 <main.main_Right+38>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71519     <main.main_Right+42>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758dd0           7704016                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x758960           7702880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbfc00001, 0x0, 0x0, 0x0}, v2_double = {0xbfc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbfc00001, 0x0, 0x0, 0x0}, v2_int64 = {0xbfc00001, 0x0}, uint128 = 0xbfc00001}
```

- **What:** It calculates with the lowest float of each register: 0 − 1.5 = -1.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71515` and is now `0x7ff75eb71519`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 98, line 124: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff75eb71519 <main.main_Right+42>:    movss  DWORD PTR [rip+0x324dd7],xmm1        # 0x7ff75ee962f8 <Eye_Angle>
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71521     <main.main_Fly>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x758dd0           7704016                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x758960           7702880                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962f8
0x7ff75ee962f8 <Eye_Angle>:    0x01    0x00    0xc0    0xbf
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbfc00001, 0x0, 0x0, 0x0}, v2_double = {0xbfc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0xbfc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbfc00001, 0x0, 0x0, 0x0}, v2_int64 = {0xbfc00001, 0x0}, uint128 = 0xbfc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is -1.5.
- **Registers:**  `rip` was `0x7ff75eb71519` and is now `0x7ff75eb71521`. The instruction is 8 bytes long (`f3 0f 11 0d d7 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff75ee962f8` were `00 00 00 00` and are now `01 00 c0 bf`. The lowest byte stands first. As a float that is -1.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+221
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 88 of 98, line 129: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff75eb7152d <main.main_Fly+12>:    je     0x7ff75eb71577 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7152f     <main.main_Fly+14>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff75eb7152d` and is now `0x7ff75eb7152f`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 98, line 130: `movss xmm2, [Fly_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x7ff75eb7152f <main.main_Fly+14>:    movss  xmm2,DWORD PTR [rip+0x119b20]        # 0x7ff75ec8b057 <Fly_Speed>
(gdb) x/4xb 0x7ff75ec8b057
0x7ff75ec8b057 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71537     <main.main_Fly+22>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ec8b057
0x7ff75ec8b057 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ec8b057`. That is the place that we call `Fly_Speed`. It copies one float, 4 bytes, from the memory at `[Fly_Speed]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb7152f` and is now `0x7ff75eb71537`. The instruction is 8 bytes long (`f3 0f 10 15 20 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ec8b057` (`Fly_Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 90 of 98, line 131: `mulss xmm2, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x7ff75eb71537 <main.main_Fly+22>:    mulss  xmm2,DWORD PTR [rip+0x317ad1]        # 0x7ff75ee89010 <Step>
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7153f     <main.main_Fly+30>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee89010
0x7ff75ee89010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee89010`. It calculates with the lowest float of each register: 200 × 0.01666667 = 3.333333. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71537` and is now `0x7ff75eb7153f`. The instruction is 8 bytes long (`f3 0f 59 15 d1 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee89010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 91 of 98, line 132: `movss xmm0, [To_Front]`

*X of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff75eb7153f <main.main_Fly+30>:    movss  xmm0,DWORD PTR [rip+0x324dd1]        # 0x7ff75ee96318 <To_Front>
(gdb) x/4xb 0x7ff75ee96318
0x7ff75ee96318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71547     <main.main_Fly+38>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee96318
0x7ff75ee96318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee96318`. It copies one float, 4 bytes, from the memory at `[To_Front]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb7153f` and is now `0x7ff75eb71547`. The instruction is 8 bytes long (`f3 0f 10 05 d1 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee96318`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 92 of 98, line 133: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff75eb71547 <main.main_Fly+38>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7154b     <main.main_Fly+42>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71547` and is now `0x7ff75eb7154b`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 98, line 134: `addss xmm0, [Eye]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff75eb7154b <main.main_Fly+42>:    addss  xmm0,DWORD PTR [rip+0x324d99]        # 0x7ff75ee962ec <Eye>
(gdb) x/4xb 0x7ff75ee962ec
0x7ff75ee962ec <Eye>:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71553     <main.main_Fly+50>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962ec
0x7ff75ee962ec <Eye>:    0x00    0x00    0x96    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43960000, 0x0, 0x0, 0x0}, v2_double = {0x43960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43960000, 0x0, 0x0, 0x0}, v2_int64 = {0x43960000, 0x0}, uint128 = 0x43960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962ec`. It calculates with the lowest float of each register: 0 + 300 = 300. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb7154b` and is now `0x7ff75eb71553`. The instruction is 8 bytes long (`f3 0f 58 05 99 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee962ec`: `00 00 96 43`. The lowest byte stands first. Reading does not change them. As a float that is 300.

#### Step 94 of 98, line 135: `movss [Eye], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff75eb71553 <main.main_Fly+50>:    movss  DWORD PTR [rip+0x324d91],xmm0        # 0x7ff75ee962ec <Eye>
(gdb) x/4xb 0x7ff75ee962ec
0x7ff75ee962ec <Eye>:    0x00    0x00    0x96    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7155b     <main.main_Fly+58>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962ec
0x7ff75ee962ec <Eye>:    0x00    0x00    0x96    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43960000, 0x0, 0x0, 0x0}, v2_double = {0x43960000, 0x0}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4396, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43960000, 0x0, 0x0, 0x0}, v2_int64 = {0x43960000, 0x0}, uint128 = 0x43960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962ec`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is 300.
- **Registers:**  `rip` was `0x7ff75eb71553` and is now `0x7ff75eb7155b`. The instruction is 8 bytes long (`f3 0f 11 05 91 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff75ee962ec`: `00 00 96 43`. The same bytes stood there before, so nothing looks different.

#### Step 95 of 98, line 136: `movss xmm0, [To_Front+4]`

*Y of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff75eb7155b <main.main_Fly+58>:    movss  xmm0,DWORD PTR [rip+0x324db9]        # 0x7ff75ee9631c <To_Front+4>
(gdb) x/4xb 0x7ff75ee9631c
0x7ff75ee9631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71563     <main.main_Fly+66>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee9631c
0x7ff75ee9631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee9631c`. It copies one float, 4 bytes, from the memory at `[To_Front+4]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff75eb7155b` and is now `0x7ff75eb71563`. The instruction is 8 bytes long (`f3 0f 10 05 b9 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee9631c`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 96 of 98, line 137: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff75eb71563 <main.main_Fly+66>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71567     <main.main_Fly+70>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71563` and is now `0x7ff75eb71567`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 98, line 138: `addss xmm0, [Eye+4]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff75eb71567 <main.main_Fly+70>:    addss  xmm0,DWORD PTR [rip+0x324d81]        # 0x7ff75ee962f0 <Eye+4>
(gdb) x/4xb 0x7ff75ee962f0
0x7ff75ee962f0 <Eye+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb7156f     <main.main_Fly+78>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962f0
0x7ff75ee962f0 <Eye+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962f0`. It calculates with the lowest float of each register: 0 + 192 = 192. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff75eb71567` and is now `0x7ff75eb7156f`. The instruction is 8 bytes long (`f3 0f 58 05 81 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff75ee962f0`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 98 of 98, line 139: `movss [Eye+4], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff75eb7156f <main.main_Fly+78>:    movss  DWORD PTR [rip+0x324d79],xmm0        # 0x7ff75ee962f0 <Eye+4>
(gdb) x/4xb 0x7ff75ee962f0
0x7ff75ee962f0 <Eye+4>:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff75eb71577     <main.main_World>
  rbx 0x7ff75ef03490     140700426450064        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff75ec8b08c     140700423860364        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2d               45                     r13 0x6a8dd0           6983120                es     0x2b               43
  rbp 0x7ff75ef03498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6a8960           6981984                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff75ef03490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff75ef03490
0x5ffe80:    0x0000000000000001    0x00007ff75eb710c9
(gdb) x/4xb 0x7ff75ee962f0
0x7ff75ee962f0 <Eye+4>:    0x00    0x00    0x40    0x43
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff75ee962f0`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is 192.
- **Registers:**  `rip` was `0x7ff75eb7156f` and is now `0x7ff75eb71577`. The instruction is 8 bytes long (`f3 0f 11 05 79 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff75ee962f0`: `00 00 40 43`. The same bytes stood there before, so nothing looks different.

---

## `walls.asm`: the source code

```nasm
;
; FILE: walls.asm
;
; DESCRIPTION:
; All walls of the map, with their pictures.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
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
  db        "Walls", 0                                          ; title of the window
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
; @brief   Flies through a map with walls.
;
; @details There are no floors yet. That is the next chapter.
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
| 18       | `extern Draw_Walls`             | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                    | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`              | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyDown`              | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 22       | `extern Load_Colors`            | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Map`               | `Load_Map` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Pictures`          | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 25       | `extern Next_Picture`           | `Next_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Open_Screen`            | `Open_Screen` is not in this file. The linker finds it in another file. |
| 27       | `extern Set_View`               | `Set_View` is not in this file. The linker finds it in another file. |
| 28       | `extern Show_Picture`           | `Show_Picture` is not in this file. The linker finds it in another file. |
| 29       | `extern Start_View`             | `Start_View` is not in this file. The linker finds it in another file. |
| 30       | `extern Step`                   | `Step` is not in this file. The linker finds it in a library. |
| 31       | `extern Stop_View`              | `Stop_View` is not in this file. The linker finds it in another file. |
| 32       | `extern To_Front`               | `To_Front` is not in this file. The linker finds it in a library. |
| 34       | `global main`                   | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 36       | `KEY_RIGHT equ 262`             | It gives a number a name: `KEY_RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `KEY_LEFT equ 263`              | It gives a number a name: `KEY_LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `KEY_UP equ 265`                | It gives a number a name: `KEY_UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 44       | `section .data`                 | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 45       | `Title:`                        | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 46       | `db "Walls", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `File_Base:`                    | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 48       | `db "../wads/freedoom2.wad", 0` | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Pictures:`                | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 50       | `db "../wads/otex.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `File_Map:`                     | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 52       | `db "../wads/book.wad", 0`      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `Name_Of_Map:`                  | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 54       | `db "MAP01", 0`                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Start_Eye:`                    | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 56       | `dd 600.0, 60.0, 56.0`          | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 57       | `dd 35.0`                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 58       | `Turn_Speed:`                   | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 59       | `dd 90.0`                       | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Fly_Speed:`                    | A name for the memory that follows. In the code, `Fly_Speed` is the address of its first byte, and `[Fly_Speed]` is what lies there. |
| 61       | `dd 200.0`                      | It writes a number into memory. `dd` means 4 bytes for each number. |
| 67       | `section .text`                 | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 77       | `main:`                         | The function `main` begins here. What it does: Flies through a map with walls. |
| 78       | `.main_Push_Registers:`         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 79       | `sub rsp, 56`                   | It makes `rsp` 56 smaller. That takes 56 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 80       | `lea rcx, [Title]`              | It works out the address of `Title` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `call Open_Screen`              | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 82       | `lea rcx, [File_Base]`          | It works out the address of `File_Base` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 84       | `lea rcx, [File_Pictures]`      | It works out the address of `File_Pictures` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `lea rcx, [File_Map]`           | It works out the address of `File_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Add_Wad`                  | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 88       | `call Load_Colors`              | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 89       | `lea rcx, [Name_Of_Map]`        | It works out the address of `Name_Of_Map` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `call Load_Map`                 | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 91       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 92       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 93       | `call Load_Pictures`            | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 94       | `movups xmm0, [Start_Eye]`      | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 95       | `movups [Eye], xmm0`            | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 96       | `.main_Next:`                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 97       | `call Next_Picture`             | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 98       | `test eax, eax`                 | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 99       | `jz .main_Close`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 100      | `mov ecx, KEY_LEFT`             | It puts the number `KEY_LEFT` (that is 263) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 101      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 102      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 103      | `jz .main_Right`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Right`. If no, it simply goes on with the next line. |
| 104      | `movss xmm0, [Turn_Speed]`      | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 105      | `mulss xmm0, [Step]`            | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 106      | `movss xmm1, [Eye_Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 107      | `addss xmm1, xmm0`              | It adds the number in `xmm0` to `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 108      | `movss [Eye_Angle], xmm1`       | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 109      | `.main_Right:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Right`. |
| 110      | `mov ecx, KEY_RIGHT`            | It puts the number `KEY_RIGHT` (that is 262) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 111      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 112      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 113      | `jz .main_Fly`                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fly`. If no, it simply goes on with the next line. |
| 114      | `movss xmm0, [Turn_Speed]`      | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 115      | `mulss xmm0, [Step]`            | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 116      | `movss xmm1, [Eye_Angle]`       | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 117      | `subss xmm1, xmm0`              | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 118      | `movss [Eye_Angle], xmm1`       | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 119      | `.main_Fly:`                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fly`. |
| 120      | `mov ecx, KEY_UP`               | It puts the number `KEY_UP` (that is 265) into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 121      | `call IsKeyDown`                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. |
| 122      | `test al, al`                   | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 123      | `jz .main_World`                | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_World`. If no, it simply goes on with the next line. |
| 124      | `movss xmm2, [Fly_Speed]`       | It reads a float (4 bytes) from the memory at the place that is called `Fly_Speed` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 125      | `mulss xmm2, [Step]`            | It multiplies `xmm2` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm2`. No flag changes. |
| 126      | `movss xmm0, [To_Front]`        | It reads a float (4 bytes) from the memory at the place that is called `To_Front` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 127      | `mulss xmm0, xmm2`              | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 128      | `addss xmm0, [Eye]`             | It adds the number in memory at the place that is called `Eye` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 129      | `movss [Eye], xmm0`             | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 130      | `movss xmm0, [To_Front+4]`      | It reads a float (4 bytes) from the memory at the address of `To_Front` plus 4 into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 131      | `mulss xmm0, xmm2`              | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 132      | `addss xmm0, [Eye+4]`           | It adds the number in memory at the address of `Eye` plus 4 to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 133      | `movss [Eye+4], xmm0`           | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 134      | `.main_World:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_World`. |
| 135      | `call Set_View`                 | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 136      | `call Start_View`               | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 137      | `call Draw_Walls`               | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 138      | `call Stop_View`                | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 139      | `call Show_Picture`             | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 140      | `jmp .main_Next`                | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 141      | `.main_Close:`                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 142      | `call Close_Screen`             | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 143      | `.main_Pop_Registers:`          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 144      | `xor eax, eax`                  | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 145      | `add rsp, 56`                   | It adds 56 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 146      | `ret`                           | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `walls` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK082
PS> ..\engine\build.ps1 walls
Built: walls.exe
PS> gdb -q .\walls.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff6d8641450 in main ()
(gdb) x/i $rip
=> 0x7ff6d8641450 <main>:    sub    rsp,0x38
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 82 walls
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 89, line 79: `sub rsp, 56`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d8641450 <main>:    sub    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d89d35d0     140698172863952        r8  0x6efb60           7273312              * rip    0x7ff6d8641454     <main+4>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x6e9f18           7249688                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xddb5616ffc54     243771093548116        cs     0x33               51
  rdx 0x6e8dc0           7245248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `rsp` held 6291080 (in hex `0x5ffe88`). The processor calculates 6291080 − 56 = 6291024 and puts the result into `rsp`. It makes room on the stack: 56 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe50`. `rip` was `0x7ff6d8641450` and is now `0x7ff6d8641454`. The instruction is 4 bytes long (`48 83 ec 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 89, line 80: `lea rcx, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x7ff6d8641454 <main+4>:    lea    rcx,[rip+0x119ba5]        # 0x7ff6d875b000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff6d89d35d0     140698172863952        r8  0x6efb60           7273312              * rip    0x7ff6d864145b     <main+11>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x6e9f18           7249688                eflags 0x206              [ PF IF ]
* rcx 0x7ff6d875b000     140698170273792        r10 0xddb5616ffc54     243771093548116        cs     0x33               51
  rdx 0x6e8dc0           7245248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d875b000` goes into `rcx`. This is the address of `Title`.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff6d875b000`. `rip` was `0x7ff6d8641454` and is now `0x7ff6d864145b`. The instruction is 7 bytes long (`48 8d 0d a5 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 89, line 81: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x7ff6d864145b <main+11>:    call   0x7ff6d8643840 <Open_Screen>
(gdb) nexti
[New Thread 21748.0x35a4]
[New Thread 21748.0x332c]
[New Thread 21748.0x5fe8]
[New Thread 21748.0x61a4]
[Thread 21748.0x61a4 exited with code 0]
[New Thread 21748.0x3418]
[New Thread 21748.0x5390]
[New Thread 21748.0x6534]
[New Thread 21748.0x62b4]
[Thread 21748.0x62b4 exited with code 0]
[Thread 21748.0x3418 exited with code 1]
[New Thread 21748.0x4c08]
[New Thread 21748.0x655c]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r8  0xe3830d20         3817016608           * rip    0x7ff6d8641460     <main+16>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x3c               60                   * r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
* rdx 0x71c18690         1908508304           * r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v8_half = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_float = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_double = {0x77002d00370035, 0x73006c006c0061}, v16_int8 = {0x35, 0x0, 0x37, 0x0, 0x2d, 0x0, 0x77, 0x0, 0x61, 0x0, 0x6c, 0x0, 0x6c, 0x0, 0x73, 0x0}, v8_int16 = {0x35, 0x37, 0x2d, 0x77, 0x61, 0x6c, 0x6c, 0x73}, v4_int32 = {0x370035, 0x77002d, 0x6c0061, 0x73006c}, v2_int64 = {0x77002d00370035, 0x73006c006c0061}, uint128 = 0x73006c006c00610077002d00370035}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ff6d89d35d0` and is now `0xf893a2eefb32555e`. `rcx` was `0x7ff6d875b000` and is now `0x3c`. `rdx` was `0x6e8dc0` and is now `0x71c18690`. `r8` was `0x6efb60` and is now `0xe3830d20`. `r9` was `0x6e9f18` and is now `0xbeeb8da01859f727`. `r10` was `0xddb5616ffc54` and is now `0x910a2dedab16071a`. `r11` was `0x5ffe88` and is now `0x94d049bb133111eb`. `rip` was `0x7ff6d864145b` and is now `0x7ff6d8641460`. The instruction is 5 bytes long (`e8 e0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 89, line 82: `lea rcx, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6d8641460 <main+16>:    lea    rcx,[rip+0x119b9f]        # 0x7ff6d875b006 <File_Base>
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r8  0xe3830d20         3817016608           * rip    0x7ff6d8641467     <main+23>
  rbx 0x7ff6d89d3490     140698172863632        r9  0xbeeb8da01859f727 -4689498868233406681   eflags 0x206              [ PF IF ]
* rcx 0x7ff6d875b006     140698170273798        r10 0x910a2dedab16071a -7995527689642047718   cs     0x33               51
  rdx 0x71c18690         1908508304             r11 0x94d049bb133111eb -7723592293110705685   ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d875b006` goes into `rcx`. This is the address of `File_Base`.
- **Registers:**  `rcx` was `0x3c` and is now `0x7ff6d875b006`. `rip` was `0x7ff6d8641460` and is now `0x7ff6d8641467`. The instruction is 7 bytes long (`48 8d 0d 9f 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 89, line 83: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x7ff6d8641467 <main+23>:    call   0x7ff6d8644afc <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864146c     <main+28>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0xcd10461          215024737            * r10 0x0                0                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0x7ff6d875b006` and is now `0xcd10461`. `rdx` was `0x71c18690` and is now `0x10000`. `r8` was `0xe3830d20` and is now `0x7ffffffffffffffc`. `r9` was `0xbeeb8da01859f727` and is now `0x0`. `r10` was `0x910a2dedab16071a` and is now `0x0`. `r11` was `0x94d049bb133111eb` and is now `0x0`. `rip` was `0x7ff6d8641467` and is now `0x7ff6d864146c`. The instruction is 5 bytes long (`e8 90 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 89, line 84: `lea rcx, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6d864146c <main+28>:    lea    rcx,[rip+0x119ba9]        # 0x7ff6d875b01c <File_Pictures>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641473     <main+35>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6d875b01c     140698170273820        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d875b01c` goes into `rcx`. This is the address of `File_Pictures`.
- **Registers:**  `rcx` was `0xcd10461` and is now `0x7ff6d875b01c`. `rip` was `0x7ff6d864146c` and is now `0x7ff6d8641473`. The instruction is 7 bytes long (`48 8d 0d a9 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 89, line 85: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x7ff6d8641473 <main+35>:    call   0x7ff6d8644afc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641478     <main+40>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x1116e914         286714132              r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6d875b01c` and is now `0x1116e914`. `rip` was `0x7ff6d8641473` and is now `0x7ff6d8641478`. The instruction is 5 bytes long (`e8 84 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 89, line 86: `lea rcx, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x7ff6d8641478 <main+40>:    lea    rcx,[rip+0x119bae]        # 0x7ff6d875b02d <File_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864147f     <main+47>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6d875b02d     140698170273837        r10 0x0                0                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d875b02d` goes into `rcx`. This is the address of `File_Map`.
- **Registers:**  `rcx` was `0x1116e914` and is now `0x7ff6d875b02d`. `rip` was `0x7ff6d8641478` and is now `0x7ff6d864147f`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 89, line 87: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x7ff6d864147f <main+47>:    call   0x7ff6d8644afc <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641484     <main+52>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9635818          157505560            * r10 0x5000000000000000 5764607523034234880    cs     0x33               51
  rdx 0x10000            65536                  r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6d875b02d` and is now `0x9635818`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x7ff6d864147f` and is now `0x7ff6d8641484`. The instruction is 5 bytes long (`e8 78 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 89, line 88: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x7ff6d8641484 <main+52>:    call   0x7ff6d86430c0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641489     <main+57>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x100              256                  * r10 0xba4016c          195297644              cs     0x33               51
  rdx 0x10000            65536                * r11 0x7ff6d8850bdc     140698171280348        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x9635818` and is now `0x100`. `r10` was `0x5000000000000000` and is now `0xba4016c`. `r11` was `0x0` and is now `0x7ff6d8850bdc`. `rip` was `0x7ff6d8641484` and is now `0x7ff6d8641489`. The instruction is 5 bytes long (`e8 37 1c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 89, line 89: `lea rcx, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x7ff6d8641489 <main+57>:    lea    rcx,[rip+0x119bae]        # 0x7ff6d875b03e <Name_Of_Map>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641490     <main+64>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x7ff6d875b03e     140698170273854        r10 0xba4016c          195297644              cs     0x33               51
  rdx 0x10000            65536                  r11 0x7ff6d8850bdc     140698171280348        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff6d875b03e` goes into `rcx`. This is the address of `Name_Of_Map`.
- **Registers:**  `rcx` was `0x100` and is now `0x7ff6d875b03e`. `rip` was `0x7ff6d8641489` and is now `0x7ff6d8641490`. The instruction is 7 bytes long (`48 8d 0d ae 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 89, line 90: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x7ff6d8641490 <main+64>:    call   0x7ff6d864301b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641495     <main+69>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x6e0070           7209072              * eflags 0x202              [ IF ]
* rcx 0x9633a54          157497940            * r10 0x1                1                      cs     0x33               51
* rdx 0x9635c90          157506704            * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7ff6d875b03e` and is now `0x9633a54`. `rdx` was `0x10000` and is now `0x9635c90`. `r9` was `0x0` and is now `0x6e0070`. `r10` was `0xba4016c` and is now `0x1`. `r11` was `0x7ff6d8850bdc` and is now `0x1`. `rip` was `0x7ff6d8641490` and is now `0x7ff6d8641495`. The instruction is 5 bytes long (`e8 86 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 89, line 91: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x7ff6d8641495 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641497     <main+71>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
  rcx 0x9633a54          157497940              r10 0x1                1                      cs     0x33               51
  rdx 0x9635c90          157506704              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d8641495` and is now `0x7ff6d8641497`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 89, line 92: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x7ff6d8641497 <main+71>:    je     0x7ff6d8641595 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864149d     <main+77>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x6e0070           7209072                eflags 0x202              [ IF ]
  rcx 0x9633a54          157497940              r10 0x1                1                      cs     0x33               51
  rdx 0x9635c90          157506704              r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d8641497` and is now `0x7ff6d864149d`. The instruction is 6 bytes long (`0f 84 f8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 89, line 93: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x7ff6d864149d <main+77>:    call   0x7ff6d864351a <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r8  0x13               19                   * rip    0x7ff6d86414a2     <main+82>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x80               128                    eflags 0x202              [ IF ]
* rcx 0x323041484345544f 3616462279400576079  * r10 0x7ff6d8951164     140698172330340        cs     0x33               51
* rdx 0x7ff6d8643312     140698169127698      * r11 0x7ff6d8950fe4     140698172329956        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xde1, 0x2801, 0x0, 0x0}, v2_double = {0x280100000de1, 0x0}, v16_int8 = {0xe1, 0xd, 0x0, 0x0, 0x1, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xde1, 0x0, 0x2801, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xde1, 0x2801, 0x0, 0x0}, v2_int64 = {0x280100000de1, 0x0}, uint128 = 0x280100000de1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v8_half = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_float = {0x7b000005, 0x0, 0x3, 0x0}, v2_double = {0x7b000005, 0x3}, v16_int8 = {0x5, 0x0, 0x0, 0x7b, 0x0, 0x0, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5, 0x7b00, 0x0, 0x0, 0x3, 0x0, 0x0, 0x0}, v4_int32 = {0x7b000005, 0x0, 0x3, 0x0}, v2_int64 = {0x7b000005, 0x3}, uint128 = 0x3000000007b000005}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x1, 0x0, 0x0}, v2_double = {0x100000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x1, 0x0, 0x0}, v2_int64 = {0x100000000, 0x0}, uint128 = 0x100000000}
```

- **What:** It calls a function that we did not write: `Load_Pictures`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x9633a54` and is now `0x323041484345544f`. `rdx` was `0x9635c90` and is now `0x7ff6d8643312`. `r8` was `0x7ffffffffffffffc` and is now `0x13`. `r9` was `0x6e0070` and is now `0x80`. `r10` was `0x1` and is now `0x7ff6d8951164`. `r11` was `0x1` and is now `0x7ff6d8950fe4`. `rip` was `0x7ff6d864149d` and is now `0x7ff6d86414a2`. The instruction is 5 bytes long (`e8 78 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 89, line 94: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x7ff6d86414a2 <main+82>:    movups xmm0,XMMWORD PTR [rip+0x119b9b]        # 0x7ff6d875b044 <Start_Eye>
(gdb) x/16xb 0x7ff6d875b044
0x7ff6d875b044 <Start_Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6d875b04c <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x13               19                   * rip    0x7ff6d86414a9     <main+89>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x323041484345544f 3616462279400576079    r10 0x7ff6d8951164     140698172330340        cs     0x33               51
  rdx 0x7ff6d8643312     140698169127698        r11 0x7ff6d8950fe4     140698172329956        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/16xb 0x7ff6d875b044
0x7ff6d875b044 <Start_Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6d875b04c <Start_Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d875b044`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x7ff6d86414a2` and is now `0x7ff6d86414a9`. The instruction is 7 bytes long (`0f 10 05 9b 9b 11 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d875b044` (`Start_Eye`): `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first. Reading does not change them.

#### Step 17 of 89, line 95: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x7ff6d86414a9 <main+89>:    movups XMMWORD PTR [rip+0x324e3c],xmm0        # 0x7ff6d89662ec <Eye>
(gdb) x/16xb 0x7ff6d89662ec
0x7ff6d89662ec <Eye>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x7ff6d89662f4 <Eye+8>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r8  0x13               19                   * rip    0x7ff6d86414b0     <main.main_Next>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x80               128                    eflags 0x202              [ IF ]
  rcx 0x323041484345544f 3616462279400576079    r10 0x7ff6d8951164     140698172330340        cs     0x33               51
  rdx 0x7ff6d8643312     140698169127698        r11 0x7ff6d8950fe4     140698172329956        ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/16xb 0x7ff6d89662ec
0x7ff6d89662ec <Eye>:    0x00    0x00    0x16    0x44    0x00    0x00    0x70    0x42
0x7ff6d89662f4 <Eye+8>:    0x00    0x00    0x60    0x42    0x00    0x00    0x0c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v8_half = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_float = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_double = {0x4270000044160000, 0x420c000042600000}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0, 0x0, 0x70, 0x42, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0xc, 0x42}, v8_int16 = {0x0, 0x4416, 0x0, 0x4270, 0x0, 0x4260, 0x0, 0x420c}, v4_int32 = {0x44160000, 0x42700000, 0x42600000, 0x420c0000}, v2_int64 = {0x4270000044160000, 0x420c000042600000}, uint128 = 0x420c0000426000004270000044160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662ec`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 600 60 56 35`
- **Registers:**  `rip` was `0x7ff6d86414a9` and is now `0x7ff6d86414b0`. The instruction is 7 bytes long (`0f 11 05 3c 4e 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d89662ec` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 16 44 00 00 70 42 00 00 60 42 00 00 0c 42`. The lowest byte stands first.

#### Step 18 of 89, line 97: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b0 <main.main_Next>:    call   0x7ff6d8643865 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414b5     <main.main_Next+5>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x10000            65536                * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
* rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x1`. `rcx` was `0x323041484345544f` and is now `0x5ffdc0`. `rdx` was `0x7ff6d8643312` and is now `0x0`. `r8` was `0x13` and is now `0x7ffffffffffffffc`. `r9` was `0x80` and is now `0x10000`. `r10` was `0x7ff6d8951164` and is now `0x0`. `r11` was `0x7ff6d8950fe4` and is now `0x246`. `rip` was `0x7ff6d86414b0` and is now `0x7ff6d86414b5`. The instruction is 5 bytes long (`e8 b0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 89, line 98: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b5 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414b7     <main.main_Next+7>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d86414b5` and is now `0x7ff6d86414b7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 89, line 99: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b7 <main.main_Next+7>:    je     0x7ff6d8641595 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414bd     <main.main_Next+13>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d86414b7` and is now `0x7ff6d86414bd`. The instruction is 6 bytes long (`0f 84 d8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 89, line 100: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6d86414bd <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414c2     <main.main_Next+18>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff6d86414bd` and is now `0x7ff6d86414c2`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 89, line 101: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414c2 <main.main_Next+18>:    call   0x7ff6d8641674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414c7     <main.main_Next+23>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                    * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff6d875b084`. `r11` was `0x246` and is now `0x1`. `rip` was `0x7ff6d86414c2` and is now `0x7ff6d86414c7`. The instruction is 5 bytes long (`e8 ad 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 89, line 102: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414c7 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414c9     <main.main_Next+25>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d86414c7` and is now `0x7ff6d86414c9`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 89, line 103: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d86414c9 <main.main_Next+25>:    je     0x7ff6d86414ef <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414ef     <main.main_Right>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d86414c9` and is now `0x7ff6d86414ef`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 89, line 110: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6d86414ef <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414f4     <main.main_Right+5>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff6d86414ef` and is now `0x7ff6d86414f4`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 89, line 111: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414f4 <main.main_Right+5>:    call   0x7ff6d8641674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414f9     <main.main_Right+10>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d86414f4` and is now `0x7ff6d86414f9`. The instruction is 5 bytes long (`e8 7b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 89, line 112: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414f9 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414fb     <main.main_Right+12>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d86414f9` and is now `0x7ff6d86414fb`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 89, line 113: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d86414fb <main.main_Right+12>:    je     0x7ff6d8641521 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641521     <main.main_Fly>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d86414fb` and is now `0x7ff6d8641521`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 89, line 120: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6d8641521 <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641526     <main.main_Fly+5>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff6d8641521` and is now `0x7ff6d8641526`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 89, line 121: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6d8641526 <main.main_Fly+5>:    call   0x7ff6d8641674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864152b     <main.main_Fly+10>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d8641526` and is now `0x7ff6d864152b`. The instruction is 5 bytes long (`e8 49 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 89, line 122: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6d864152b <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864152d     <main.main_Fly+12>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d864152b` and is now `0x7ff6d864152d`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 89, line 123: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d864152d <main.main_Fly+12>:    je     0x7ff6d8641577 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641577     <main.main_World>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d864152d` and is now `0x7ff6d8641577`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 89, line 135: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6d8641577 <main.main_World>:    call   0x7ff6d86445b0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864157c     <main.main_World+5>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rip` was `0x7ff6d8641577` and is now `0x7ff6d864157c`. The instruction is 5 bytes long (`e8 34 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 89, line 136: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6d864157c <main.main_World+5>:    call   0x7ff6d86449b2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x95c89c0          157059520            * rip    0x7ff6d8641581     <main.main_World+10>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x95c8a80          157059712              r10 0x7ff6d875b084     140698170273924        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rcx` was `0x109` and is now `0x95c8a80`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x95c89c0`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x1` and is now `0x0`. `rip` was `0x7ff6d864157c` and is now `0x7ff6d8641581`. The instruction is 5 bytes long (`e8 31 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 89, line 137: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6d8641581 <main.main_World+10>:    call   0x7ff6d8645077 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6d89cb048     140698172829768      * r8  0x962c8f0          157468912            * rip    0x7ff6d8641586     <main.main_World+15>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x962c8f0          157468912            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x96d0070          158138480              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rax` was `0x0` and is now `0x7ff6d89cb048`. `rcx` was `0x95c8a80` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x95c89c0` and is now `0x962c8f0`. `r9` was `0x0` and is now `0x962c8f0`. `r10` was `0x7ff6d875b084` and is now `0x96d0070`. `rip` was `0x7ff6d8641581` and is now `0x7ff6d8641586`. The instruction is 5 bytes long (`e8 f1 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 89, line 138: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6d8641586 <main.main_World+15>:    call   0x7ff6d86449fe <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x9612340          157360960            * rip    0x7ff6d864158b     <main.main_World+20>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x9613410          157365264            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rax` was `0x7ff6d89cb048` and is now `0x0`. `rcx` was `0xff` and is now `0x9613410`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x962c8f0` and is now `0x9612340`. `r9` was `0x962c8f0` and is now `0x0`. `r10` was `0x96d0070` and is now `0x4`. `r11` was `0x0` and is now `0x5ff9e0`. `rip` was `0x7ff6d8641586` and is now `0x7ff6d864158b`. The instruction is 5 bytes long (`e8 73 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 89, line 139: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6d864158b <main.main_World+20>:    call   0x7ff6d86438a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6d8641590     <main.main_World+25>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x74af30           7647024              * r10 0xc1f0             49648                  cs     0x33               51
* rdx 0x0                0                    * r11 0x301800           3151872                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x9613410` and is now `0x74af30`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9612340` and is now `0x0`. `r10` was `0x4` and is now `0xc1f0`. `r11` was `0x5ff9e0` and is now `0x301800`. `rip` was `0x7ff6d864158b` and is now `0x7ff6d8641590`. The instruction is 5 bytes long (`e8 14 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 89, line 140: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6d8641590 <main.main_World+25>:    jmp    0x7ff6d86414b0 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6d86414b0     <main.main_Next>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x74af30           7647024                r10 0xc1f0             49648                  cs     0x33               51
  rdx 0x0                0                      r11 0x301800           3151872                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6d8641590` and is now `0x7ff6d86414b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 89, line 97: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b0 <main.main_Next>:    call   0x7ff6d8643865 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414b5     <main.main_Next+5>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x10000            65536                  eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                    * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x74af30` and is now `0x5ffdc0`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r9` was `0x0` and is now `0x10000`. `r10` was `0xc1f0` and is now `0x0`. `r11` was `0x301800` and is now `0x246`. `rip` was `0x7ff6d86414b0` and is now `0x7ff6d86414b5`. The instruction is 5 bytes long (`e8 b0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 89, line 98: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b5 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414b7     <main.main_Next+7>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d86414b5` and is now `0x7ff6d86414b7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 89, line 99: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b7 <main.main_Next+7>:    je     0x7ff6d8641595 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414bd     <main.main_Next+13>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d86414b7` and is now `0x7ff6d86414bd`. The instruction is 6 bytes long (`0f 84 d8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 89, line 100: `mov ecx, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6d86414bd <main.main_Next+13>:    mov    ecx,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414c2     <main.main_Next+18>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x202              [ IF ]
* rcx 0x107              263                    r10 0x0                0                      cs     0x33               51
  rdx 0x0                0                      r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It puts the number 263 (in hex `0x107`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdc0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x107`. `rip` was `0x7ff6d86414bd` and is now `0x7ff6d86414c2`. The instruction is 5 bytes long (`b9 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 89, line 101: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414c2 <main.main_Next+18>:    call   0x7ff6d8641674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414c7     <main.main_Next+23>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                * eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                  * r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                    * r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x7ff6d875b084`. `r11` was `0x246` and is now `0x2`. `rip` was `0x7ff6d86414c2` and is now `0x7ff6d86414c7`. The instruction is 5 bytes long (`e8 ad 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 89, line 102: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414c7 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414c9     <main.main_Next+25>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d86414c7` and is now `0x7ff6d86414c9`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 89, line 103: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d86414c9 <main.main_Next+25>:    je     0x7ff6d86414ef <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414ef     <main.main_Right>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d86414c9` and is now `0x7ff6d86414ef`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 89, line 110: `mov ecx, KEY_RIGHT`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6d86414ef <main.main_Right>:    mov    ecx,0x106
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414f4     <main.main_Right+5>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It puts the number 262 (in hex `0x106`) into `ecx`. That fills 4 bytes. Before, `ecx` held 263 (in hex `0x107`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x107` and is now `0x106`. `rip` was `0x7ff6d86414ef` and is now `0x7ff6d86414f4`. The instruction is 5 bytes long (`b9 06 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 89, line 111: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414f4 <main.main_Right+5>:    call   0x7ff6d8641674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414f9     <main.main_Right+10>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d86414f4` and is now `0x7ff6d86414f9`. The instruction is 5 bytes long (`e8 7b 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 89, line 112: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414f9 <main.main_Right+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414fb     <main.main_Right+12>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d86414f9` and is now `0x7ff6d86414fb`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 89, line 113: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d86414fb <main.main_Right+12>:    je     0x7ff6d8641521 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641521     <main.main_Fly>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fly`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d86414fb` and is now `0x7ff6d8641521`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 89, line 120: `mov ecx, KEY_UP`

*load the key*

```text
(gdb) x/i $rip
=> 0x7ff6d8641521 <main.main_Fly>:    mov    ecx,0x109
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641526     <main.main_Fly+5>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
* rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It puts the number 265 (in hex `0x109`) into `ecx`. That fills 4 bytes. Before, `ecx` held 262 (in hex `0x106`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x106` and is now `0x109`. `rip` was `0x7ff6d8641521` and is now `0x7ff6d8641526`. The instruction is 5 bytes long (`b9 09 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 89, line 121: `call IsKeyDown`

*is it held?*

```text
(gdb) x/i $rip
=> 0x7ff6d8641526 <main.main_Fly+5>:    call   0x7ff6d8641674 <IsKeyDown>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864152b     <main.main_Fly+10>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `IsKeyDown`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x7ff6d8641526` and is now `0x7ff6d864152b`. The instruction is 5 bytes long (`e8 49 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 89, line 122: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x7ff6d864152b <main.main_Fly+10>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864152d     <main.main_Fly+12>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d864152b` and is now `0x7ff6d864152d`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 89, line 123: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d864152d <main.main_Fly+12>:    je     0x7ff6d8641577 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641577     <main.main_World>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x246              [ PF ZF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_World`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d864152d` and is now `0x7ff6d8641577`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 89, line 135: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x7ff6d8641577 <main.main_World>:    call   0x7ff6d86445b0 <Set_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864157c     <main.main_World+5>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                * eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x2                2                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rip` was `0x7ff6d8641577` and is now `0x7ff6d864157c`. The instruction is 5 bytes long (`e8 34 30 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 89, line 136: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x7ff6d864157c <main.main_World+5>:    call   0x7ff6d86449b2 <Start_View>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                    * r8  0x9612340          157360960            * rip    0x7ff6d8641581     <main.main_World+10>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x9612400          157361152              r10 0x7ff6d875b084     140698170273924        cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rcx` was `0x109` and is now `0x9612400`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x7ffffffffffffffc` and is now `0x9612340`. `r9` was `0x10000` and is now `0x0`. `r11` was `0x2` and is now `0x0`. `rip` was `0x7ff6d864157c` and is now `0x7ff6d8641581`. The instruction is 5 bytes long (`e8 31 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 89, line 137: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x7ff6d8641581 <main.main_World+10>:    call   0x7ff6d8645077 <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x7ff6d89cb048     140698172829768      * r8  0x962c8f0          157468912            * rip    0x7ff6d8641586     <main.main_World+15>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x962c8f0          157468912            * eflags 0x202              [ IF ]
* rcx 0xff               255                  * r10 0x96d0070          158138480              cs     0x33               51
* rdx 0x0                0                      r11 0x0                0                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rax` was `0x0` and is now `0x7ff6d89cb048`. `rcx` was `0x9612400` and is now `0xff`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x9612340` and is now `0x962c8f0`. `r9` was `0x0` and is now `0x962c8f0`. `r10` was `0x7ff6d875b084` and is now `0x96d0070`. `rip` was `0x7ff6d8641581` and is now `0x7ff6d8641586`. The instruction is 5 bytes long (`e8 f1 3a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 89, line 138: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x7ff6d8641586 <main.main_World+15>:    call   0x7ff6d86449fe <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r8  0x95c89c0          157059520            * rip    0x7ff6d864158b     <main.main_World+20>
  rbx 0x7ff6d89d3490     140698172863632      * r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x95c9a90          157063824            * r10 0x4                4                      cs     0x33               51
* rdx 0x5ffe28           6290984              * r11 0x5ff9e0           6289888                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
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
- **Registers:**  `rax` was `0x7ff6d89cb048` and is now `0x0`. `rcx` was `0xff` and is now `0x95c9a90`. `rdx` was `0x0` and is now `0x5ffe28`. `r8` was `0x962c8f0` and is now `0x95c89c0`. `r9` was `0x962c8f0` and is now `0x0`. `r10` was `0x96d0070` and is now `0x4`. `r11` was `0x0` and is now `0x5ff9e0`. `rip` was `0x7ff6d8641586` and is now `0x7ff6d864158b`. The instruction is 5 bytes long (`e8 73 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 89, line 139: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff6d864158b <main.main_World+20>:    call   0x7ff6d86438a4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r8  0x0                0                    * rip    0x7ff6d8641590     <main.main_World+25>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
* rcx 0x74af30           7647024              * r10 0x1                1                      cs     0x33               51
* rdx 0x0                0                    * r11 0x301800           3151872                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x783e, 0xd2ed, 0x386, 0x3ff4, 0x783e, 0xd2ed, 0x386, 0x3ff4}, v8_half = {0x783e, 0xd2ed, 0x386, 0x3ff4, 0x783e, 0xd2ed, 0x386, 0x3ff4}, v4_float = {0xd2ed783e, 0x3ff40386, 0xd2ed783e, 0x3ff40386}, v2_double = {0x3ff40386d2ed783e, 0x3ff40386d2ed783e}, v16_int8 = {0x3e, 0x78, 0xed, 0xd2, 0x86, 0x3, 0xf4, 0x3f, 0x3e, 0x78, 0xed, 0xd2, 0x86, 0x3, 0xf4, 0x3f}, v8_int16 = {0x783e, 0xd2ed, 0x386, 0x3ff4, 0x783e, 0xd2ed, 0x386, 0x3ff4}, v4_int32 = {0xd2ed783e, 0x3ff40386, 0xd2ed783e, 0x3ff40386}, v2_int64 = {0x3ff40386d2ed783e, 0x3ff40386d2ed783e}, uint128 = 0x3ff40386d2ed783e3ff40386d2ed783e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2840, 0x5fbc, 0xb160, 0x3fbf, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2840, 0x5fbc, 0xb160, 0x3fbf, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x5fbc2840, 0x3fbfb160, 0x0, 0x0}, v2_double = {0x3fbfb1605fbc2840, 0x0}, v16_int8 = {0x40, 0x28, 0xbc, 0x5f, 0x60, 0xb1, 0xbf, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2840, 0x5fbc, 0xb160, 0x3fbf, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x5fbc2840, 0x3fbfb160, 0x0, 0x0}, v2_int64 = {0x3fbfb1605fbc2840, 0x0}, uint128 = 0x3fbfb1605fbc2840}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x95c9a90` and is now `0x74af30`. `rdx` was `0x5ffe28` and is now `0x0`. `r8` was `0x95c89c0` and is now `0x0`. `r10` was `0x4` and is now `0x1`. `r11` was `0x5ff9e0` and is now `0x301800`. `rip` was `0x7ff6d864158b` and is now `0x7ff6d8641590`. The instruction is 5 bytes long (`e8 14 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 89, line 140: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x7ff6d8641590 <main.main_World+25>:    jmp    0x7ff6d86414b0 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r8  0x0                0                    * rip    0x7ff6d86414b0     <main.main_Next>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x74af30           7647024                r10 0x1                1                      cs     0x33               51
  rdx 0x0                0                      r11 0x301800           3151872                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff6d8641590` and is now `0x7ff6d86414b0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 89, line 97: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x7ff6d86414b0 <main.main_Next>:    call   0x7ff6d8643865 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6d86414b5     <main.main_Next+5>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x74af30           7647024              * r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x301800           3151872                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x1` and is now `0x3`. `rip` was `0x7ff6d86414b0` and is now `0x7ff6d86414b5`. The instruction is 5 bytes long (`e8 b0 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 89, line 98: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b5 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6d86414b7     <main.main_Next+7>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x74af30           7647024                r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x301800           3151872                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x7ff6d86414b5` and is now `0x7ff6d86414b7`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 89, line 99: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x7ff6d86414b7 <main.main_Next+7>:    je     0x7ff6d8641595 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x0                0                    * rip    0x7ff6d8641595     <main.main_Close>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x246              [ PF ZF IF ]
  rcx 0x74af30           7647024                r10 0x3                3                      cs     0x33               51
  rdx 0x0                0                      r11 0x301800           3151872                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff6d86414b7` and is now `0x7ff6d8641595`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 89, line 142: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x7ff6d8641595 <main.main_Close>:    call   0x7ff6d86438b2 <Close_Screen>
(gdb) nexti
[Thread 21748.0x655c exited with code 0]
[Thread 21748.0x4c08 exited with code 1]
(gdb) info registers
  rax 0x0                0                    * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864159a     <main.main_Pop_Regi…
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                    * eflags 0x206              [ PF IF ]
* rcx 0x3                3                    * r10 0x7ff6d8774aa3     140698170378915        cs     0x33               51
* rdx 0x7ff6d8774aa3     140698170378915      * r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x74af30` and is now `0x3`. `rdx` was `0x0` and is now `0x7ff6d8774aa3`. `r8` was `0x0` and is now `0x7ffffffffffffffc`. `r10` was `0x3` and is now `0x7ff6d8774aa3`. `r11` was `0x301800` and is now `0x246`. `rip` was `0x7ff6d8641595` and is now `0x7ff6d864159a`. The instruction is 5 bytes long (`e8 18 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 89, line 144: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff6d864159a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864159c     <main.main_Pop_Regi…
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x3                3                      r10 0x7ff6d8774aa3     140698170378915        cs     0x33               51
  rdx 0x7ff6d8774aa3     140698170378915        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff6d864159a` and is now `0x7ff6d864159c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 89, line 145: `add rsp, 56`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff6d864159c <main.main_Pop_Registers+2>:    add    rsp,0x38
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86415a0     <main.main_Pop_Regi…
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                    * eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6d8774aa3     140698170378915        cs     0x33               51
  rdx 0x7ff6d8774aa3     140698170378915        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff6d86410c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff6d87581c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 56 = 6291080 and puts the result into `rsp`. It gives 56 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe88`. `rip` was `0x7ff6d864159c` and is now `0x7ff6d86415a0`. The instruction is 4 bytes long (`48 83 c4 38`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 66 of 89, line 146: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff6d86415a0 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86410c9     <__tmainCRTStartup+…
  rbx 0x7ff6d89d3490     140698172863632        r9  0x0                0                      eflags 0x206              [ PF IF ]
  rcx 0x3                3                      r10 0x7ff6d8774aa3     140698170378915        cs     0x33               51
  rdx 0x7ff6d8774aa3     140698170378915        r11 0x246              582                    ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6e8dc0           7245248                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x6e8950           7244112                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff6d87581c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff6d86410c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff6d86415a0` and is now `0x7ff6d86410c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 64 d8 f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+121
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 67 of 89, line 103: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d86414c9 <main.main_Next+25>:    je     0x7ff6d86414ef <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414cb     <main.main_Next+27>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6b8dc0           7048640                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6b8950           7047504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d86414c9` and is now `0x7ff6d86414cb`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 89, line 104: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff6d86414cb <main.main_Next+27>:    movss  xmm0,DWORD PTR [rip+0x119b81]        # 0x7ff6d875b054 <Turn_Speed>
(gdb) x/4xb 0x7ff6d875b054
0x7ff6d875b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414d3     <main.main_Next+35>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6b8dc0           7048640                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6b8950           7047504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d875b054
0x7ff6d875b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d875b054`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d86414cb` and is now `0x7ff6d86414d3`. The instruction is 8 bytes long (`f3 0f 10 05 81 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d875b054` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 69 of 89, line 105: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6d86414d3 <main.main_Next+35>:    mulss  xmm0,DWORD PTR [rip+0x317b35]        # 0x7ff6d8959010 <Step>
(gdb) x/4xb 0x7ff6d8959010
0x7ff6d8959010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414db     <main.main_Next+43>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6b8dc0           7048640                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6b8950           7047504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d8959010
0x7ff6d8959010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d8959010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d86414d3` and is now `0x7ff6d86414db`. The instruction is 8 bytes long (`f3 0f 59 05 35 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d8959010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 70 of 89, line 106: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d86414db <main.main_Next+43>:    movss  xmm1,DWORD PTR [rip+0x324e15]        # 0x7ff6d89662f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414e3     <main.main_Next+51>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6b8dc0           7048640                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6b8950           7047504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d86414db` and is now `0x7ff6d86414e3`. The instruction is 8 bytes long (`f3 0f 10 0d 15 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d89662f8`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 71 of 89, line 107: `addss xmm1, xmm0`

*turn to the left*

```text
(gdb) x/i $rip
=> 0x7ff6d86414e3 <main.main_Next+51>:    addss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414e7     <main.main_Next+55>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6b8dc0           7048640                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6b8950           7047504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** It calculates with the lowest float of each register: 35 + 1.5 = 36.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d86414e3` and is now `0x7ff6d86414e7`. The instruction is 4 bytes long (`f3 0f 58 c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 89, line 108: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6d86414e7 <main.main_Next+55>:    movss  DWORD PTR [rip+0x324e09],xmm1        # 0x7ff6d89662f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414ef     <main.main_Right>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x107              263                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x6b8dc0           7048640                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6b8950           7047504                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x12    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42120000, 0x0, 0x0, 0x0}, v2_double = {0x42120000, 0x0}, v16_int8 = {0x0, 0x0, 0x12, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4212, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42120000, 0x0, 0x0, 0x0}, v2_int64 = {0x42120000, 0x0}, uint128 = 0x42120000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 36.5.
- **Registers:**  `rip` was `0x7ff6d86414e7` and is now `0x7ff6d86414ef`. The instruction is 8 bytes long (`f3 0f 11 0d 09 4e 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d89662f8` were `00 00 0c 42` and are now `00 00 12 42`. The lowest byte stands first. As a float that is 36.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+171
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 73 of 89, line 113: `jz .main_Fly`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d86414fb <main.main_Right+12>:    je     0x7ff6d8641521 <main.main_Fly>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d86414fd     <main.main_Right+14>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x768dc0           7769536                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x768950           7768400                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d86414fb` and is now `0x7ff6d86414fd`. The instruction is 2 bytes long (`74 24`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 89, line 114: `movss xmm0, [Turn_Speed]`

*degrees in one second*

```text
(gdb) x/i $rip
=> 0x7ff6d86414fd <main.main_Right+14>:    movss  xmm0,DWORD PTR [rip+0x119b4f]        # 0x7ff6d875b054 <Turn_Speed>
(gdb) x/4xb 0x7ff6d875b054
0x7ff6d875b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641505     <main.main_Right+22>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x768dc0           7769536                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x768950           7768400                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d875b054
0x7ff6d875b054 <Turn_Speed>:    0x00    0x00    0xb4    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42b40000, 0x0, 0x0, 0x0}, v2_double = {0x42b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42b40000, 0x0, 0x0, 0x0}, v2_int64 = {0x42b40000, 0x0}, uint128 = 0x42b40000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d875b054`. That is the place that we call `Turn_Speed`. It copies one float, 4 bytes, from the memory at `[Turn_Speed]` into `xmm0`. The number is 90. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d86414fd` and is now `0x7ff6d8641505`. The instruction is 8 bytes long (`f3 0f 10 05 4f 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d875b054` (`Turn_Speed`): `00 00 b4 42`. The lowest byte stands first. Reading does not change them. As a float that is 90.

#### Step 75 of 89, line 115: `mulss xmm0, [Step]`

*degrees in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6d8641505 <main.main_Right+22>:    mulss  xmm0,DWORD PTR [rip+0x317b03]        # 0x7ff6d8959010 <Step>
(gdb) x/4xb 0x7ff6d8959010
0x7ff6d8959010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864150d     <main.main_Right+30>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x768dc0           7769536                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x768950           7768400                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d8959010
0x7ff6d8959010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d8959010`. It calculates with the lowest float of each register: 90 × 0.01666667 = 1.5. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d8641505` and is now `0x7ff6d864150d`. The instruction is 8 bytes long (`f3 0f 59 05 03 7b 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d8959010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 76 of 89, line 116: `movss xmm1, [Eye_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x7ff6d864150d <main.main_Right+30>:    movss  xmm1,DWORD PTR [rip+0x324de3]        # 0x7ff6d89662f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641515     <main.main_Right+38>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x768dc0           7769536                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x768950           7768400                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x420c0000, 0x0, 0x0, 0x0}, v2_double = {0x420c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x420c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x420c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x420c0000, 0x0}, uint128 = 0x420c0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662f8`. It copies one float, 4 bytes, from the memory at `[Eye_Angle]` into `xmm1`. The number is 35. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d864150d` and is now `0x7ff6d8641515`. The instruction is 8 bytes long (`f3 0f 10 0d e3 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d89662f8`: `00 00 0c 42`. The lowest byte stands first. Reading does not change them. As a float that is 35.

#### Step 77 of 89, line 117: `subss xmm1, xmm0`

*turn to the right*

```text
(gdb) x/i $rip
=> 0x7ff6d8641515 <main.main_Right+38>:    subss  xmm1,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641519     <main.main_Right+42>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x768dc0           7769536                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x768950           7768400                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fc00001, 0x0, 0x0, 0x0}, v2_double = {0x3fc00001, 0x0}, v16_int8 = {0x1, 0x0, 0xc0, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3fc0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fc00001, 0x0, 0x0, 0x0}, v2_int64 = {0x3fc00001, 0x0}, uint128 = 0x3fc00001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** It calculates with the lowest float of each register: 35 − 1.5 = 33.5. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d8641515` and is now `0x7ff6d8641519`. The instruction is 4 bytes long (`f3 0f 5c c8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 89, line 118: `movss [Eye_Angle], xmm1`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6d8641519 <main.main_Right+42>:    movss  DWORD PTR [rip+0x324dd7],xmm1        # 0x7ff6d89662f8 <Eye_Angle>
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x0c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641521     <main.main_Fly>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x106              262                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x768dc0           7769536                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x768950           7768400                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662f8
0x7ff6d89662f8 <Eye_Angle>:    0x00    0x00    0x06    0x42
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42060000, 0x0, 0x0, 0x0}, v2_double = {0x42060000, 0x0}, v16_int8 = {0x0, 0x0, 0x6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4206, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42060000, 0x0, 0x0, 0x0}, v2_int64 = {0x42060000, 0x0}, uint128 = 0x42060000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662f8`. It copies one float, 4 bytes, from `xmm1` into the memory at `[Eye_Angle]`. The number is 33.5.
- **Registers:**  `rip` was `0x7ff6d8641519` and is now `0x7ff6d8641521`. The instruction is 8 bytes long (`f3 0f 11 0d d7 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff6d89662f8` were `00 00 0c 42` and are now `00 00 06 42`. The lowest byte stands first. As a float that is 33.5.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```powershell
(gdb) run
(gdb) tbreak *main+221
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 79 of 89, line 123: `jz .main_World`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x7ff6d864152d <main.main_Fly+12>:    je     0x7ff6d8641577 <main.main_World>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864152f     <main.main_Fly+14>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff6d864152d` and is now `0x7ff6d864152f`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 89, line 124: `movss xmm2, [Fly_Speed]`

*units in one second*

```text
(gdb) x/i $rip
=> 0x7ff6d864152f <main.main_Fly+14>:    movss  xmm2,DWORD PTR [rip+0x119b21]        # 0x7ff6d875b058 <Fly_Speed>
(gdb) x/4xb 0x7ff6d875b058
0x7ff6d875b058 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641537     <main.main_Fly+22>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d875b058
0x7ff6d875b058 <Fly_Speed>:    0x00    0x00    0x48    0x43
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43480000, 0x0, 0x0, 0x0}, v2_double = {0x43480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4348, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43480000, 0x0, 0x0, 0x0}, v2_int64 = {0x43480000, 0x0}, uint128 = 0x43480000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d875b058`. That is the place that we call `Fly_Speed`. It copies one float, 4 bytes, from the memory at `[Fly_Speed]` into `xmm2`. The number is 200. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d864152f` and is now `0x7ff6d8641537`. The instruction is 8 bytes long (`f3 0f 10 15 21 9b 11 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d875b058` (`Fly_Speed`): `00 00 48 43`. The lowest byte stands first. Reading does not change them. As a float that is 200.

#### Step 81 of 89, line 125: `mulss xmm2, [Step]`

*units in this picture*

```text
(gdb) x/i $rip
=> 0x7ff6d8641537 <main.main_Fly+22>:    mulss  xmm2,DWORD PTR [rip+0x317ad1]        # 0x7ff6d8959010 <Step>
(gdb) x/4xb 0x7ff6d8959010
0x7ff6d8959010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864153f     <main.main_Fly+30>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d8959010
0x7ff6d8959010 <Step>:    0x89    0x88    0x88    0x3c
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d8959010`. It calculates with the lowest float of each register: 200 × 0.01666667 = 3.333333. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d8641537` and is now `0x7ff6d864153f`. The instruction is 8 bytes long (`f3 0f 59 15 d1 7a 31 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d8959010`: `89 88 88 3c`. The lowest byte stands first. Reading does not change them. As a float that is 0.01666667.

#### Step 82 of 89, line 126: `movss xmm0, [To_Front]`

*X of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff6d864153f <main.main_Fly+30>:    movss  xmm0,DWORD PTR [rip+0x324dd1]        # 0x7ff6d8966318 <To_Front>
(gdb) x/4xb 0x7ff6d8966318
0x7ff6d8966318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641547     <main.main_Fly+38>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d8966318
0x7ff6d8966318 <To_Front>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d8966318`. It copies one float, 4 bytes, from the memory at `[To_Front]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d864153f` and is now `0x7ff6d8641547`. The instruction is 8 bytes long (`f3 0f 10 05 d1 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d8966318`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 83 of 89, line 127: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff6d8641547 <main.main_Fly+38>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864154b     <main.main_Fly+42>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d8641547` and is now `0x7ff6d864154b`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 89, line 128: `addss xmm0, [Eye]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff6d864154b <main.main_Fly+42>:    addss  xmm0,DWORD PTR [rip+0x324d99]        # 0x7ff6d89662ec <Eye>
(gdb) x/4xb 0x7ff6d89662ec
0x7ff6d89662ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641553     <main.main_Fly+50>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662ec
0x7ff6d89662ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662ec`. It calculates with the lowest float of each register: 0 + 600 = 600. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d864154b` and is now `0x7ff6d8641553`. The instruction is 8 bytes long (`f3 0f 58 05 99 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d89662ec`: `00 00 16 44`. The lowest byte stands first. Reading does not change them. As a float that is 600.

#### Step 85 of 89, line 129: `movss [Eye], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6d8641553 <main.main_Fly+50>:    movss  DWORD PTR [rip+0x324d91],xmm0        # 0x7ff6d89662ec <Eye>
(gdb) x/4xb 0x7ff6d89662ec
0x7ff6d89662ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864155b     <main.main_Fly+58>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662ec
0x7ff6d89662ec <Eye>:    0x00    0x00    0x16    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44160000, 0x0, 0x0, 0x0}, v2_double = {0x44160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4416, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44160000, 0x0, 0x0, 0x0}, v2_int64 = {0x44160000, 0x0}, uint128 = 0x44160000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662ec`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye]`. The number is 600.
- **Registers:**  `rip` was `0x7ff6d8641553` and is now `0x7ff6d864155b`. The instruction is 8 bytes long (`f3 0f 11 05 91 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6d89662ec`: `00 00 16 44`. The same bytes stood there before, so nothing looks different.

#### Step 86 of 89, line 130: `movss xmm0, [To_Front+4]`

*Y of the arrow*

```text
(gdb) x/i $rip
=> 0x7ff6d864155b <main.main_Fly+58>:    movss  xmm0,DWORD PTR [rip+0x324db9]        # 0x7ff6d896631c <To_Front+4>
(gdb) x/4xb 0x7ff6d896631c
0x7ff6d896631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641563     <main.main_Fly+66>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d896631c
0x7ff6d896631c <To_Front+4>:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d896631c`. It copies one float, 4 bytes, from the memory at `[To_Front+4]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x7ff6d864155b` and is now `0x7ff6d8641563`. The instruction is 8 bytes long (`f3 0f 10 05 b9 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d896631c`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 87 of 89, line 131: `mulss xmm0, xmm2`

*as long as one step*

```text
(gdb) x/i $rip
=> 0x7ff6d8641563 <main.main_Fly+66>:    mulss  xmm0,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641567     <main.main_Fly+70>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40555556, 0x0, 0x0, 0x0}, v2_double = {0x40555556, 0x0}, v16_int8 = {0x56, 0x55, 0x55, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x5556, 0x4055, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40555556, 0x0, 0x0, 0x0}, v2_int64 = {0x40555556, 0x0}, uint128 = 0x40555556}
```

- **What:** It calculates with the lowest float of each register: 0 × 3.333333 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d8641563` and is now `0x7ff6d8641567`. The instruction is 4 bytes long (`f3 0f 59 c2`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 89, line 132: `addss xmm0, [Eye+4]`

*add the old place*

```text
(gdb) x/i $rip
=> 0x7ff6d8641567 <main.main_Fly+70>:    addss  xmm0,DWORD PTR [rip+0x324d81]        # 0x7ff6d89662f0 <Eye+4>
(gdb) x/4xb 0x7ff6d89662f0
0x7ff6d89662f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d864156f     <main.main_Fly+78>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662f0
0x7ff6d89662f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662f0`. It calculates with the lowest float of each register: 0 + 60 = 60. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x7ff6d8641567` and is now `0x7ff6d864156f`. The instruction is 8 bytes long (`f3 0f 58 05 81 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff6d89662f0`: `00 00 70 42`. The lowest byte stands first. Reading does not change them. As a float that is 60.

#### Step 89 of 89, line 133: `movss [Eye+4], xmm0`

*store it*

```text
(gdb) x/i $rip
=> 0x7ff6d864156f <main.main_Fly+78>:    movss  DWORD PTR [rip+0x324d79],xmm0        # 0x7ff6d89662f0 <Eye+4>
(gdb) x/4xb 0x7ff6d89662f0
0x7ff6d89662f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff6d8641577     <main.main_World>
  rbx 0x7ff6d89d3490     140698172863632        r9  0x10000            65536                  eflags 0x206              [ PF IF ]
  rcx 0x109              265                    r10 0x7ff6d875b084     140698170273924        cs     0x33               51
  rdx 0x0                0                      r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x2e               46                     r13 0x7c8dc0           8162752                es     0x2b               43
  rbp 0x7ff6d89d3498     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x7c8950           8161616                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff6d89d3490    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff6d89d3490
0x5ffe80:    0x0000000000000001    0x00007ff6d86410c9
(gdb) x/4xb 0x7ff6d89662f0
0x7ff6d89662f0 <Eye+4>:    0x00    0x00    0x70    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42700000, 0x0, 0x0, 0x0}, v2_double = {0x42700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42700000, 0x0, 0x0, 0x0}, v2_int64 = {0x42700000, 0x0}, uint128 = 0x42700000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x7ff6d89662f0`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Eye+4]`. The number is 60.
- **Registers:**  `rip` was `0x7ff6d864156f` and is now `0x7ff6d8641577`. The instruction is 8 bytes long (`f3 0f 11 05 79 4d 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x7ff6d89662f0`: `00 00 70 42`. The same bytes stood there before, so nothing looks different.

**This page shows the steps 46 to 98 of the 98 steps of `door`.** You find all of them in the extra book [57-walls.pdf](../textbook/steps/57-walls.pdf).

---

## More Programs

The extra book [57-walls.pdf](../textbook/steps/57-walls.pdf) shows the steps of the other programs of this chapter, too: `broken` (38), `fixed` (38), `flicker` (99), `poster` (125).

[Back to Week 82](WEEK082.md)
