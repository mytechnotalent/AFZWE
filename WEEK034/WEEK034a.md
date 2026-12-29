# Week 34a: Every Line and Every Step in GDB

This is the second notebook of [Week 34](WEEK034.md), *The Stack: Your Own Room and Stack Overflow*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 33a](../WEEK033/WEEK033a.md) has stopped. There you also find the source code of `digits`, and the way into `gdb`.

#### Step 1 of 86, line 37: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01450 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d07170     140701112234352        r8  0x727190           7500176              * rip    0x7ff787d01451     <main+1>
  rbx 0x7ff787d07040     140701112234048        r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d014c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff787d07040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff787d01450` and is now `0x7ff787d01451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d07040`.

#### Step 2 of 86, line 38: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01451 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d07170     140701112234352        r8  0x727190           7500176              * rip    0x7ff787d01453     <main+3>
  rbx 0x7ff787d07040     140701112234048        r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
0x5ffe88:    0x00007ff787d010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff787d014c0    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff787d01451` and is now `0x7ff787d01453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 86, line 39: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01453 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d07170     140701112234352        r8  0x727190           7500176              * rip    0x7ff787d01455     <main+5>
  rbx 0x7ff787d07040     140701112234048        r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d014c0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe78` becomes `0x5ffe70`. Then the number 7450512 (in hex `0x71af90`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe70`. `rip` was `0x7ff787d01453` and is now `0x7ff787d01455`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe70`, holds `90 af 71 00 00 00 00 00`. As a number that is 7450512 (in hex `0x71af90`).

#### Step 4 of 86, line 40: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01455 <main+5>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d07170     140701112234352        r8  0x727190           7500176              * rip    0x7ff787d01459     <main+9>
  rbx 0x7ff787d07040     140701112234048        r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** `rsp` held 6291056 (in hex `0x5ffe70`). The processor calculates 6291056 − 32 = 6291024 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe50`. `rip` was `0x7ff787d01455` and is now `0x7ff787d01459`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 5 of 86, line 41: `mov ebx, NUMBER`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff787d01459 <main+9>:    mov    ebx,0x1fb
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d07170     140701112234352        r8  0x727190           7500176              * rip    0x7ff787d0145e     <main+14>
* rbx 0x1fb              507                    r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It puts the number 507 (in hex `0x1fb`) into `ebx`. That fills 4 bytes. Before, `ebx` held `0x87d07040`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x7ff787d07040` and is now `0x1fb`. `rip` was `0x7ff787d01459` and is now `0x7ff787d0145e`. The instruction is 5 bytes long (`bb fb 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 86, line 42: `mov r12d, BASE`

*load the divisor*

```text
(gdb) x/i $rip
=> 0x7ff787d0145e <main+14>:    mov    r12d,0xa
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d07170     140701112234352        r8  0x727190           7500176              * rip    0x7ff787d01464     <main+20>
  rbx 0x1fb              507                    r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It puts the number 10 (in hex `0xa`) into `r12d`. That fills 4 bytes. Before, `r12d` held `1`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x1` and is now `0xa`. `rip` was `0x7ff787d0145e` and is now `0x7ff787d01464`. The instruction is 6 bytes long (`41 bc 0a 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 86, line 43: `mov r13d, 0`

*no digit is on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01464 <main+20>:    mov    r13d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ff787d07170     140701112234352        r8  0x727190           7500176              * rip    0x7ff787d0146a     <main.main_Split>
  rbx 0x1fb              507                    r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It puts the number `0` into `r13d`. That fills 4 bytes. Before, `r13d` held `0x71af90`. That old number is gone now. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x71af90` and is now `0x0`. `rip` was `0x7ff787d01464` and is now `0x7ff787d0146a`. The instruction is 6 bytes long (`41 bd 00 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 86, line 45: `mov eax, ebx`

*load what is left*

```text
(gdb) x/i $rip
=> 0x7ff787d0146a <main.main_Split>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x1fb              507                    r8  0x727190           7500176              * rip    0x7ff787d0146c     <main.main_Split+2>
  rbx 0x1fb              507                    r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x71af90           7450512                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is 507 (in hex `0x1fb`). Before, `eax` held `0x87d07170`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff787d07170` and is now `0x1fb`. `rip` was `0x7ff787d0146a` and is now `0x7ff787d0146c`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 86, line 46: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff787d0146c <main.main_Split+2>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1fb              507                    r8  0x727190           7500176              * rip    0x7ff787d0146e     <main.main_Split+4>
  rbx 0x1fb              507                    r9  0x723628           7484968              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held 7450512 (in hex `0x71af90`).
- **Registers:**  `rdx` was `0x71af90` and is now `0x0`. `rip` was `0x7ff787d0146c` and is now `0x7ff787d0146e`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 86, line 47: `div r12d`

*edx is the last digit*

```text
(gdb) x/i $rip
=> 0x7ff787d0146e <main.main_Split+4>:    div    r12d
(gdb) stepi
(gdb) info registers
* rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d01471     <main.main_Split+7>
  rbx 0x1fb              507                    r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
* rdx 0x7                7                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 507. It is divided by `r12d`, which is 10. Division gives two results: 507 : 10 = 50, remainder 7. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1fb` and is now `0x32`. `rdx` was `0x0` and is now `0x7`. `rip` was `0x7ff787d0146e` and is now `0x7ff787d01471`. The instruction is 3 bytes long (`41 f7 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 86, line 48: `mov ebx, eax`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x7ff787d01471 <main.main_Split+7>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d01473     <main.main_Split+9>
* rbx 0x32               50                     r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x7                7                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 50 (in hex `0x32`). Before, `ebx` held 507 (in hex `0x1fb`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x1fb` and is now `0x32`. `rip` was `0x7ff787d01471` and is now `0x7ff787d01473`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 86, line 49: `push rdx`

*put the digit on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01473 <main.main_Split+9>:    push   rdx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d01474     <main.main_Split+10>
  rbx 0x32               50                     r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x7                7                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `7` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff787d01473` and is now `0x7ff787d01474`. The instruction is 1 byte long (`52`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `07 00 00 00 00 00 00 00`. As a number that is `7`.

#### Step 13 of 86, line 50: `inc r13d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff787d01474 <main.main_Split+10>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d01477     <main.main_Split+13>
  rbx 0x32               50                     r9  0x723628           7484968              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x7                7                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** `r13d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r13` was `0x0` and is now `0x1`. `rip` was `0x7ff787d01474` and is now `0x7ff787d01477`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 86, line 51: `cmp ebx, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff787d01477 <main.main_Split+13>:    cmp    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d0147a     <main.main_Split+16>
  rbx 0x32               50                     r9  0x723628           7484968                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x7                7                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** `cmp` compares `ebx`, which holds 50 (in hex `0x32`), with the number `0`. Secretly it subtracts: 50 − 0 = 50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff787d01477` and is now `0x7ff787d0147a`. The instruction is 3 bytes long (`83 fb 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 86, line 52: `jne .main_Split`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff787d0147a <main.main_Split+16>:    jne    0x7ff787d0146a <main.main_Split>
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d0146a     <main.main_Split>
  rbx 0x32               50                     r9  0x723628           7484968                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x7                7                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Split`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff787d0147a` and is now `0x7ff787d0146a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 86, line 45: `mov eax, ebx`

*load what is left*

```text
(gdb) x/i $rip
=> 0x7ff787d0146a <main.main_Split>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d0146c     <main.main_Split+2>
  rbx 0x32               50                     r9  0x723628           7484968                eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x7                7                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is 50 (in hex `0x32`). The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff787d0146a` and is now `0x7ff787d0146c`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 86, line 46: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff787d0146c <main.main_Split+2>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x32               50                     r8  0x727190           7500176              * rip    0x7ff787d0146e     <main.main_Split+4>
  rbx 0x32               50                     r9  0x723628           7484968              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
* rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `7`.
- **Registers:**  `rdx` was `0x7` and is now `0x0`. `rip` was `0x7ff787d0146c` and is now `0x7ff787d0146e`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 86, line 47: `div r12d`

*edx is the last digit*

```text
(gdb) x/i $rip
=> 0x7ff787d0146e <main.main_Split+4>:    div    r12d
(gdb) stepi
(gdb) info registers
* rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d01471     <main.main_Split+7>
  rbx 0x32               50                     r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 50. It is divided by `r12d`, which is 10. Division gives two results: 50 : 10 = 5, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x32` and is now `0x5`. `rip` was `0x7ff787d0146e` and is now `0x7ff787d01471`. The instruction is 3 bytes long (`41 f7 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 86, line 48: `mov ebx, eax`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x7ff787d01471 <main.main_Split+7>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d01473     <main.main_Split+9>
* rbx 0x5                5                      r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `5`. Before, `ebx` held 50 (in hex `0x32`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x32` and is now `0x5`. `rip` was `0x7ff787d01471` and is now `0x7ff787d01473`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 86, line 49: `push rdx`

*put the digit on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01473 <main.main_Split+9>:    push   rdx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d01474     <main.main_Split+10>
  rbx 0x5                5                      r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff787d01473` and is now `0x7ff787d01474`. The instruction is 1 byte long (`52`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 21 of 86, line 50: `inc r13d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff787d01474 <main.main_Split+10>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d01477     <main.main_Split+13>
  rbx 0x5                5                      r9  0x723628           7484968              * eflags 0x202              [ IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** `r13d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r13` was `0x1` and is now `0x2`. `rip` was `0x7ff787d01474` and is now `0x7ff787d01477`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 86, line 51: `cmp ebx, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff787d01477 <main.main_Split+13>:    cmp    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d0147a     <main.main_Split+16>
  rbx 0x5                5                      r9  0x723628           7484968              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** `cmp` compares `ebx`, which holds `5`, with the number `0`. Secretly it subtracts: 5 − 0 = 5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff787d01477` and is now `0x7ff787d0147a`. The instruction is 3 bytes long (`83 fb 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 86, line 52: `jne .main_Split`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff787d0147a <main.main_Split+16>:    jne    0x7ff787d0146a <main.main_Split>
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d0146a     <main.main_Split>
  rbx 0x5                5                      r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Split`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff787d0147a` and is now `0x7ff787d0146a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 86, line 45: `mov eax, ebx`

*load what is left*

```text
(gdb) x/i $rip
=> 0x7ff787d0146a <main.main_Split>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d0146c     <main.main_Split+2>
  rbx 0x5                5                      r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `5`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x7ff787d0146a` and is now `0x7ff787d0146c`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 86, line 46: `xor edx, edx`

*clear the upper half*

```text
(gdb) x/i $rip
=> 0x7ff787d0146c <main.main_Split+2>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r8  0x727190           7500176              * rip    0x7ff787d0146e     <main.main_Split+4>
  rbx 0x5                5                      r9  0x723628           7484968              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x0                0                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x7ff787d0146c` and is now `0x7ff787d0146e`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 86, line 47: `div r12d`

*edx is the last digit*

```text
(gdb) x/i $rip
=> 0x7ff787d0146e <main.main_Split+4>:    div    r12d
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d01471     <main.main_Split+7>
  rbx 0x5                5                      r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
* rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** The number to divide stands in `edx` and `eax` together. That is 5. It is divided by `r12d`, which is 10. Division gives two results: 5 : 10 = 0, remainder 5. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x5` and is now `0x0`. `rdx` was `0x0` and is now `0x5`. `rip` was `0x7ff787d0146e` and is now `0x7ff787d01471`. The instruction is 3 bytes long (`41 f7 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 86, line 48: `mov ebx, eax`

*keep the rest*

```text
(gdb) x/i $rip
=> 0x7ff787d01471 <main.main_Split+7>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d01473     <main.main_Split+9>
* rbx 0x0                0                      r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `0`. Before, `ebx` held `5`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x5` and is now `0x0`. `rip` was `0x7ff787d01471` and is now `0x7ff787d01473`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 86, line 49: `push rdx`

*put the digit on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01473 <main.main_Split+9>:    push   rdx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d01474     <main.main_Split+10>
  rbx 0x0                0                      r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000005    0x0000000000000000
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `5` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff787d01473` and is now `0x7ff787d01474`. The instruction is 1 byte long (`52`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `05 00 00 00 00 00 00 00`. As a number that is `5`.

#### Step 29 of 86, line 50: `inc r13d`

*count it*

```text
(gdb) x/i $rip
=> 0x7ff787d01474 <main.main_Split+10>:    inc    r13d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d01477     <main.main_Split+13>
  rbx 0x0                0                      r9  0x723628           7484968              * eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000005    0x0000000000000000
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** `r13d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r13` was `0x2` and is now `0x3`. `rip` was `0x7ff787d01474` and is now `0x7ff787d01477`. The instruction is 3 bytes long (`41 ff c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 86, line 51: `cmp ebx, 0`

*is anything left?*

```text
(gdb) x/i $rip
=> 0x7ff787d01477 <main.main_Split+13>:    cmp    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d0147a     <main.main_Split+16>
  rbx 0x0                0                      r9  0x723628           7484968              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000005    0x0000000000000000
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** `cmp` compares `ebx`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff787d01477` and is now `0x7ff787d0147a`. The instruction is 3 bytes long (`83 fb 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 86, line 52: `jne .main_Split`

*yes, go on*

```text
(gdb) x/i $rip
=> 0x7ff787d0147a <main.main_Split+16>:    jne    0x7ff787d0146a <main.main_Split>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d0147c     <main.main_Show>
  rbx 0x0                0                      r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x0000000000000005    0x0000000000000000
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff787d0147a` and is now `0x7ff787d0147c`. The instruction is 2 bytes long (`75 ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 86, line 54: `pop rcx`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff787d0147c <main.main_Show>:    pop    rcx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d0147d     <main.main_Show+1>
  rbx 0x0                0                      r9  0x723628           7484968                eflags 0x246              [ PF ZF IF ]
* rcx 0x5                5                      r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rcx`: `5`. Then `rsp` becomes 8 larger: `0x5ffe38` becomes `0x5ffe40`.
- **Registers:**  `rcx` was `0x1` and is now `0x5`. `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff787d0147c` and is now `0x7ff787d0147d`. The instruction is 1 byte long (`59`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `05 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 33 of 86, line 55: `add ecx, '0'`

*turn it into a letter*

```text
(gdb) x/i $rip
=> 0x7ff787d0147d <main.main_Show+1>:    add    ecx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d01480     <main.main_Show+4>
  rbx 0x0                0                      r9  0x723628           7484968              * eflags 0x206              [ PF IF ]
* rcx 0x35               53                     r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** `ecx` held `5`. The processor calculates 5 + 48 = 53 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x5` and is now `0x35`. `rip` was `0x7ff787d0147d` and is now `0x7ff787d01480`. The instruction is 3 bytes long (`83 c1 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 86, line 56: `call Put`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff787d01480 <main.main_Show+4>:    call   0x7ff787d014a0 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d014a0     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x35               53                     r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff787d01485    0x0000000000000000
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d01485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff787d01480` and is now `0x7ff787d014a0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `85 14 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d01485`.

#### Step 35 of 86, line 80: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a0 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d014a1     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x35               53                     r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe38` becomes `0x5ffe30`. Then the number `0x7ff787d07048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff787d014a0` and is now `0x7ff787d014a1`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe30`, holds `48 70 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d07048`.

#### Step 36 of 86, line 81: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x7ff787d014a1 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d014a4     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x35               53                     r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
* rbp 0x5ffe30           0x5ffe30               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6290992 (in hex `0x5ffe30`). Before, `rbp` held `0x7ff787d07048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff787d07048` and is now `0x5ffe30`. `rip` was `0x7ff787d014a1` and is now `0x7ff787d014a4`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 86, line 82: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x7ff787d014a4 <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d014a8     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723628           7484968                eflags 0x206              [ PF IF ]
  rcx 0x35               53                     r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe30           0x5ffe30               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe30           0x5ffe30               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0011 0000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0011 0000 result = 6290992`
- **Registers:**  `rip` was `0x7ff787d014a4` and is now `0x7ff787d014a8`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 86, line 83: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a8 <Put.Put_Push_Registers+8>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x727190           7500176              * rip    0x7ff787d014ac     <Put.Put_Show>
  rbx 0x0                0                      r9  0x723628           7484968              * eflags 0x202              [ IF ]
  rcx 0x35               53                     r10 0xfdef8b2f92c6     279205274161862        cs     0x33               51
  rdx 0x5                5                      r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe30           0x5ffe30               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d07048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe40:    0x0000000000000000    0x0000000000000007
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff787d014a8` and is now `0x7ff787d014ac`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 86, line 85: `call putchar`

*show the letter*

```text
(gdb) x/i $rip
=> 0x7ff787d014ac <Put.Put_Show>:    call   0x7ff787d02730 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0x35               53                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b1     <Put.Put_Pop_Regist…
  rbx 0x0                0                    * r9  0x723750           7485264              * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x1                1                      cs     0x33               51
* rdx 0x10000            65536                * r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe30           0x5ffe30               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d07048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe40:    0x0000000000000000    0x0000000000000007
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 53 (in hex `0x35`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x35`. `rcx` was `0x35` and is now `0x5ffdc0`. `rdx` was `0x5` and is now `0x10000`. `r8` was `0x727190` and is now `0x7ffffffffffffffc`. `r9` was `0x723628` and is now `0x723750`. `r10` was `0xfdef8b2f92c6` and is now `0x1`. `r11` was `0x5ffe88` and is now `0x1`. `rip` was `0x7ff787d014ac` and is now `0x7ff787d014b1`. The instruction is 5 bytes long (`e8 7f 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 86, line 87: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x7ff787d014b1 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b4     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x5ffe30           0x5ffe30               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is 6290992 (in hex `0x5ffe30`). Before, `rsp` held `0x5ffe10`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe30`. `rip` was `0x7ff787d014b1` and is now `0x7ff787d014b4`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 41 of 86, line 88: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014b4 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b5     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
* rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff787d01485    0x0000000000000000
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff787d07048`. Then `rsp` becomes 8 larger: `0x5ffe30` becomes `0x5ffe38`.
- **Registers:**  `rbp` was `0x5ffe30` and is now `0x7ff787d07048`. `rsp` was `0x5ffe30` and is now `0x5ffe38`. `rip` was `0x7ff787d014b4` and is now `0x7ff787d014b5`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe30`. There stood `48 70 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 42 of 86, line 89: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d014b5 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01485     <main.main_Show+9>
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x3                3                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d01485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff787d014b5` and is now `0x7ff787d01485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `85 14 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 86, line 57: `dec r13d`

*one digit less*

```text
(gdb) x/i $rip
=> 0x7ff787d01485 <main.main_Show+9>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01488     <main.main_Show+12>
  rbx 0x0                0                      r9  0x723750           7485264              * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** `r13d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r13` was `0x3` and is now `0x2`. `rip` was `0x7ff787d01485` and is now `0x7ff787d01488`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 86, line 58: `jnz .main_Show`

*repeat for all digits*

```text
(gdb) x/i $rip
=> 0x7ff787d01488 <main.main_Show+12>:    jne    0x7ff787d0147c <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0147c     <main.main_Show>
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x0000000000000000    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff787d01488` and is now `0x7ff787d0147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 86, line 54: `pop rcx`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff787d0147c <main.main_Show>:    pop    rcx
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0147d     <main.main_Show+1>
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x202              [ IF ]
* rcx 0x0                0                      r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rcx`: `0`. Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x0`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff787d0147c` and is now `0x7ff787d0147d`. The instruction is 1 byte long (`59`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 86, line 55: `add ecx, '0'`

*turn it into a letter*

```text
(gdb) x/i $rip
=> 0x7ff787d0147d <main.main_Show+1>:    add    ecx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01480     <main.main_Show+4>
  rbx 0x0                0                      r9  0x723750           7485264              * eflags 0x206              [ PF IF ]
* rcx 0x30               48                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** `ecx` held `0`. The processor calculates 0 + 48 = 48 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x0` and is now `0x30`. `rip` was `0x7ff787d0147d` and is now `0x7ff787d01480`. The instruction is 3 bytes long (`83 c1 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 86, line 56: `call Put`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff787d01480 <main.main_Show+4>:    call   0x7ff787d014a0 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a0     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d01485    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d01485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff787d01480` and is now `0x7ff787d014a0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `85 14 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d01485`.

#### Step 48 of 86, line 80: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a0 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a1     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe40` becomes `0x5ffe38`. Then the number `0x7ff787d07048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe38`. `rip` was `0x7ff787d014a0` and is now `0x7ff787d014a1`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe38`, holds `48 70 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d07048`.

#### Step 49 of 86, line 81: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x7ff787d014a1 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a4     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
* rbp 0x5ffe38           0x5ffe38               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291000 (in hex `0x5ffe38`). Before, `rbp` held `0x7ff787d07048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff787d07048` and is now `0x5ffe38`. `rip` was `0x7ff787d014a1` and is now `0x7ff787d014a4`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 86, line 82: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x7ff787d014a4 <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a8     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x723750           7485264                eflags 0x206              [ PF IF ]
  rcx 0x30               48                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe38           0x5ffe38               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe30           0x5ffe30               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe30:    0x00007ff787d07048    0x00007ff787d07048
0x5ffe40:    0x00007ff787d01485    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0011 1000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0011 0000 result = 6290992`
- **Registers:**  `rsp` was `0x5ffe38` and is now `0x5ffe30`. `rip` was `0x7ff787d014a4` and is now `0x7ff787d014a8`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 51 of 86, line 83: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a8 <Put.Put_Push_Registers+8>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x35               53                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014ac     <Put.Put_Show>
  rbx 0x0                0                      r9  0x723750           7485264              * eflags 0x202              [ IF ]
  rcx 0x30               48                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe38           0x5ffe38               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe10           0x5ffe10               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d07048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d07048
0x5ffe40:    0x00007ff787d01485    0x0000000000000007
```

- **What:** `rsp` held 6290992 (in hex `0x5ffe30`). The processor calculates 6290992 − 32 = 6290960 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe30` and is now `0x5ffe10`. `rip` was `0x7ff787d014a8` and is now `0x7ff787d014ac`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 52 of 86, line 85: `call putchar`

*show the letter*

```text
(gdb) x/i $rip
=> 0x7ff787d014ac <Put.Put_Show>:    call   0x7ff787d02730 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b1     <Put.Put_Pop_Regist…
  rbx 0x0                0                    * r9  0x1                1                    * eflags 0x206              [ PF IF ]
* rcx 0x5ffdc0           6290880              * r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe38           0x5ffe38               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe10           0x5ffe10               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe10:    0x00007ff787d07048    0x00007ffd15eb983e
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d07048
0x5ffe40:    0x00007ff787d01485    0x0000000000000007
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 48 (in hex `0x30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x35` and is now `0x30`. `rcx` was `0x30` and is now `0x5ffdc0`. `r9` was `0x723750` and is now `0x1`. `r10` was `0x1` and is now `0x7ffd15fe9e80`. `rip` was `0x7ff787d014ac` and is now `0x7ff787d014b1`. The instruction is 5 bytes long (`e8 7f 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 86, line 87: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x7ff787d014b1 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b4     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x5ffe38           0x5ffe38               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe38           0x5ffe38               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe38:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is 6291000 (in hex `0x5ffe38`). Before, `rsp` held `0x5ffe10`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x5ffe10` and is now `0x5ffe38`. `rip` was `0x7ff787d014b1` and is now `0x7ff787d014b4`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 54 of 86, line 88: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014b4 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b5     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
* rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d01485    0x0000000000000007
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff787d07048`. Then `rsp` becomes 8 larger: `0x5ffe38` becomes `0x5ffe40`.
- **Registers:**  `rbp` was `0x5ffe38` and is now `0x7ff787d07048`. `rsp` was `0x5ffe38` and is now `0x5ffe40`. `rip` was `0x7ff787d014b4` and is now `0x7ff787d014b5`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe38`. There stood `48 70 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 86, line 89: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d014b5 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01485     <main.main_Show+9>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x206              [ PF IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x2                2                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d01485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff787d014b5` and is now `0x7ff787d01485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `85 14 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 86, line 57: `dec r13d`

*one digit less*

```text
(gdb) x/i $rip
=> 0x7ff787d01485 <main.main_Show+9>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01488     <main.main_Show+12>
  rbx 0x0                0                      r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** `r13d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r13` was `0x2` and is now `0x1`. `rip` was `0x7ff787d01485` and is now `0x7ff787d01488`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 86, line 58: `jnz .main_Show`

*repeat for all digits*

```text
(gdb) x/i $rip
=> 0x7ff787d01488 <main.main_Show+12>:    jne    0x7ff787d0147c <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0147c     <main.main_Show>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdc0           6290880                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000007    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Show`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff787d01488` and is now `0x7ff787d0147c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 86, line 54: `pop rcx`

*take the last digit off*

```text
(gdb) x/i $rip
=> 0x7ff787d0147c <main.main_Show>:    pop    rcx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0147d     <main.main_Show+1>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x7                7                      r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rcx`: `7`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rcx` was `0x5ffdc0` and is now `0x7`. `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff787d0147c` and is now `0x7ff787d0147d`. The instruction is 1 byte long (`59`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `07 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 86, line 55: `add ecx, '0'`

*turn it into a letter*

```text
(gdb) x/i $rip
=> 0x7ff787d0147d <main.main_Show+1>:    add    ecx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01480     <main.main_Show+4>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x37               55                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** `ecx` held `7`. The processor calculates 7 + 48 = 55 and puts the result into `ecx`.
- **Registers:**  `rcx` was `0x7` and is now `0x37`. `rip` was `0x7ff787d0147d` and is now `0x7ff787d01480`. The instruction is 3 bytes long (`83 c1 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 86, line 56: `call Put`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff787d01480 <main.main_Show+4>:    call   0x7ff787d014a0 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a0     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x37               55                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d01485    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d01485`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff787d01480` and is now `0x7ff787d014a0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `85 14 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d01485`.

#### Step 61 of 86, line 80: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a0 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a1     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x37               55                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff787d07048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff787d014a0` and is now `0x7ff787d014a1`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `48 70 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d07048`.

#### Step 62 of 86, line 81: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x7ff787d014a1 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a4     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x37               55                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
* rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291008 (in hex `0x5ffe40`). Before, `rbp` held `0x7ff787d07048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff787d07048` and is now `0x5ffe40`. `rip` was `0x7ff787d014a1` and is now `0x7ff787d014a4`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 86, line 82: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x7ff787d014a4 <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a8     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x37               55                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0100 0000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0100 0000 result = 6291008`
- **Registers:**  `rip` was `0x7ff787d014a4` and is now `0x7ff787d014a8`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 86, line 83: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a8 <Put.Put_Push_Registers+8>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014ac     <Put.Put_Show>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x37               55                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d07048
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff787d014a8` and is now `0x7ff787d014ac`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 65 of 86, line 85: `call putchar`

*show the letter*

```text
(gdb) x/i $rip
=> 0x7ff787d014ac <Put.Put_Show>:    call   0x7ff787d02730 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b1     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d07048
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 55 (in hex `0x37`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x30` and is now `0x37`. `rcx` was `0x37` and is now `0x5ffdd0`. `rip` was `0x7ff787d014ac` and is now `0x7ff787d014b1`. The instruction is 5 bytes long (`e8 7f 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 86, line 87: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x7ff787d014b1 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b4     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01485
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is 6291008 (in hex `0x5ffe40`). Before, `rsp` held `0x5ffe20`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff787d014b1` and is now `0x7ff787d014b4`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 67 of 86, line 88: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014b4 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b5     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
* rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d01485    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff787d07048`. Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbp` was `0x5ffe40` and is now `0x7ff787d07048`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff787d014b4` and is now `0x7ff787d014b5`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `48 70 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 68 of 86, line 89: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d014b5 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01485     <main.main_Show+9>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x1                1                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d01485`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff787d014b5` and is now `0x7ff787d01485`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `85 14 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 69 of 86, line 57: `dec r13d`

*one digit less*

```text
(gdb) x/i $rip
=> 0x7ff787d01485 <main.main_Show+9>:    dec    r13d
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01488     <main.main_Show+12>
  rbx 0x0                0                      r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** `r13d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r13` was `0x1` and is now `0x0`. `rip` was `0x7ff787d01485` and is now `0x7ff787d01488`. The instruction is 3 bytes long (`41 ff cd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 86, line 58: `jnz .main_Show`

*repeat for all digits*

```text
(gdb) x/i $rip
=> 0x7ff787d01488 <main.main_Show+12>:    jne    0x7ff787d0147c <main.main_Show>
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0148a     <main.main_End>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff787d01488` and is now `0x7ff787d0148a`. The instruction is 2 bytes long (`75 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 86, line 60: `mov ecx, 10`

*load the code for a new line*

```text
(gdb) x/i $rip
=> 0x7ff787d0148a <main.main_End>:    mov    ecx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0148f     <main.main_End+5>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
* rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It puts the number 10 (in hex `0xa`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0x5ffdd0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x5ffdd0` and is now `0xa`. `rip` was `0x7ff787d0148a` and is now `0x7ff787d0148f`. The instruction is 5 bytes long (`b9 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 86, line 61: `call Put`

*end the line*

```text
(gdb) x/i $rip
=> 0x7ff787d0148f <main.main_End+5>:    call   0x7ff787d014a0 <Put.Put_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a0     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d01494    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff787d01494`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Put`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff787d0148f` and is now `0x7ff787d014a0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `94 14 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d01494`.

#### Step 73 of 86, line 80: `push rbp`

*push rbp to the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a0 <Put.Put_Push_Registers>:    push   rbp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a1     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01494
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe48` becomes `0x5ffe40`. Then the number `0x7ff787d07048` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe40`. `rip` was `0x7ff787d014a0` and is now `0x7ff787d014a1`. The instruction is 1 byte long (`55`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe40`, holds `48 70 d0 87 f7 7f 00 00`. As a number that is `0x7ff787d07048`.

#### Step 74 of 86, line 81: `mov rbp, rsp`

*remember where rsp is*

```text
(gdb) x/i $rip
=> 0x7ff787d014a1 <Put.Put_Push_Registers+1>:    mov    rbp,rsp
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a4     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x246              [ PF ZF IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
* rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01494
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It copies 8 bytes from `rsp` into `rbp`. The number is 6291008 (in hex `0x5ffe40`). Before, `rbp` held `0x7ff787d07048`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rbp` was `0x7ff787d07048` and is now `0x5ffe40`. `rip` was `0x7ff787d014a1` and is now `0x7ff787d014a4`. The instruction is 3 bytes long (`48 89 e5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 86, line 82: `and rsp, -16`

*round down to 16 bytes*

```text
(gdb) x/i $rip
=> 0x7ff787d014a4 <Put.Put_Push_Registers+4>:    and    rsp,0xfffffffffffffff0
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014a8     <Put.Put_Push_Regis…
  rbx 0x0                0                      r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01494
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0100 0000 first1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 1111 0000 second0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0101 1111 1111 1110 0100 0000 result = 6291008`
- **Registers:**  `rip` was `0x7ff787d014a4` and is now `0x7ff787d014a8`. The instruction is 4 bytes long (`48 83 e4 f0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 86, line 83: `sub rsp, 32`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014a8 <Put.Put_Push_Registers+8>:    sub    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x37               55                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014ac     <Put.Put_Show>
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0xa                10                     r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d07048
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01494
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
```

- **What:** `rsp` held 6291008 (in hex `0x5ffe40`). The processor calculates 6291008 − 32 = 6290976 and puts the result into `rsp`. It makes room on the stack: 32 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe40` and is now `0x5ffe20`. `rip` was `0x7ff787d014a8` and is now `0x7ff787d014ac`. The instruction is 4 bytes long (`48 83 ec 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 77 of 86, line 85: `call putchar`

*show the letter*

```text
(gdb) x/i $rip
=> 0x7ff787d014ac <Put.Put_Show>:    call   0x7ff787d02730 <putchar>
(gdb) nexti
(gdb) info registers
* rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b1     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
* rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x00000000005ffe90    0x00000000005ffe90
0x5ffe30:    0x00007ff787d07048    0x00007ff787d07048
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01494
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
```

- **What:** It calls a function that we did not write: `putchar`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x37` and is now `0xa`. `rcx` was `0xa` and is now `0x5ffdd0`. `rip` was `0x7ff787d014ac` and is now `0x7ff787d014b1`. The instruction is 5 bytes long (`e8 7f 12 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 86, line 87: `mov rsp, rbp`

*go back to the old place*

```text
(gdb) x/i $rip
=> 0x7ff787d014b1 <Put.Put_Pop_Registers>:    mov    rsp,rbp
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b4     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x5ffe40           0x5ffe40               r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe40           0x5ffe40               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe40:    0x00007ff787d07048    0x00007ff787d01494
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
```

- **What:** It copies 8 bytes from `rbp` into `rsp`. The number is 6291008 (in hex `0x5ffe40`). Before, `rsp` held `0x5ffe20`. That old number is gone now. `rbp` still holds its number, because `mov` only copies.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe40`. `rip` was `0x7ff787d014b1` and is now `0x7ff787d014b4`. The instruction is 3 bytes long (`48 89 ec`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 79 of 86, line 88: `pop rbp`

*pop rbp from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d014b4 <Put.Put_Pop_Registers+3>:    pop    rbp
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d014b5     <Put.Put_Pop_Regist…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
* rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff787d01494    0x00007ff787d07040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x000000000071af90
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbp`: `0x7ff787d07048`. Then `rsp` becomes 8 larger: `0x5ffe40` becomes `0x5ffe48`.
- **Registers:**  `rbp` was `0x5ffe40` and is now `0x7ff787d07048`. `rsp` was `0x5ffe40` and is now `0x5ffe48`. `rip` was `0x7ff787d014b4` and is now `0x7ff787d014b5`. The instruction is 1 byte long (`5d`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe40`. There stood `48 70 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 80 of 86, line 89: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff787d014b5 <Put.Put_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xa                10                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01494     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d01494`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff787d014b5` and is now `0x7ff787d01494`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `94 14 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 81 of 86, line 63: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x7ff787d01494 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d01496     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x1                1                    * eflags 0x246              [ PF ZF IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff787d07040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x7ff787d01494` and is now `0x7ff787d01496`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 86, line 64: `add rsp, 32`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d01496 <main.main_Pop_Registers+2>:    add    rsp,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0149a     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x1                1                    * eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                     r13 0x0                0                      es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe70           0x5ffe70               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe70:    0x000000000071af90    0x0000000000000001
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d014c0
```

- **What:** `rsp` held 6291024 (in hex `0x5ffe50`). The processor calculates 6291024 + 32 = 6291056 and puts the result into `rsp`. It gives 32 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe70`. `rip` was `0x7ff787d01496` and is now `0x7ff787d0149a`. The instruction is 4 bytes long (`48 83 c4 20`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 83 of 86, line 65: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d0149a <main.main_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0149c     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0xa                10                     ds     0x2b               43
  rdi 0x3f               63                   * r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff787d07040
0x5ffe88:    0x00007ff787d010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff787d014c0    0x00000000005ffedc
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: 7450512 (in hex `0x71af90`). Then `rsp` becomes 8 larger: `0x5ffe70` becomes `0x5ffe78`.
- **Registers:**  `rsp` was `0x5ffe70` and is now `0x5ffe78`. `r13` was `0x0` and is now `0x71af90`. `rip` was `0x7ff787d0149a` and is now `0x7ff787d0149c`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe70`. There stood `90 af 71 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 84 of 86, line 66: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d0149c <main.main_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0149e     <main.main_Pop_Regi…
  rbx 0x0                0                      r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff787d07040    0x00007ff787d010c9
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d014c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe78` becomes `0x5ffe80`.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe80`. `r12` was `0xa` and is now `0x1`. `rip` was `0x7ff787d0149c` and is now `0x7ff787d0149e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe78`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 85 of 86, line 67: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff787d0149e <main.main_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d0149f     <main.main_Pop_Regi…
* rbx 0x7ff787d07040     140701112234048        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe88           0x5ffe88               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe88:    0x00007ff787d010c9    0x00007ff700000002
0x5ffe98:    0x00007ff700000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff787d014c0    0x00000000005ffedc
0x5ffeb8:    0x0000000000000000    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x7ff787d07040`. Then `rsp` becomes 8 larger: `0x5ffe80` becomes `0x5ffe88`.
- **Registers:**  `rbx` was `0x0` and is now `0x7ff787d07040`. `rsp` was `0x5ffe80` and is now `0x5ffe88`. `rip` was `0x7ff787d0149e` and is now `0x7ff787d0149f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe80`. There stood `40 70 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 86 of 86, line 68: `ret`

*return to Windows*

```text
(gdb) x/i $rip
=> 0x7ff787d0149f <main.main_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff787d010c9     <__tmainCRTStartup+…
  rbx 0x7ff787d07040     140701112234048        r9  0x1                1                      eflags 0x202              [ IF ]
  rcx 0x5ffdd0           6290896                r10 0x7ffd15fe9e80     140724972461696        cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3f               63                     r13 0x71af90           7450512                es     0x2b               43
  rbp 0x7ff787d07048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe90           0x5ffe90               r15 0x71de50           7462480                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe90:    0x00007ff700000002    0x00007ff700000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff787d014c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
0x5ffec0:    0x0000000000000000    0x0000000000000000
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff787d010c9`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe90`. `rip` was `0x7ff787d0149f` and is now `0x7ff787d010c9`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe88`. There stood `c9 10 d0 87 f7 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [24-stack.pdf](../textbook/steps/24-stack.pdf) shows the steps of the other programs of this chapter, too: `broken` (5), `calculator` (16), `fixed` (6), `order` (7), `trace` (8), `undo` (11).

[Back to Week 34](WEEK034.md)
