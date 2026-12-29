# Week 56a: Every Line and Every Step in GDB

This is the second notebook of [Week 56](WEEK056.md), *Trees and Hash Tables: Finding Things Quickly*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 55a](../WEEK055/WEEK055a.md) has stopped. There you also find the source code of `tree`, and the way into `gdb`.

#### Step 18 of 450, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1489 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7cdf18
0x7cdf18:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1491     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf18
0x7cdf18:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8183568 (in hex `0x7cdf10`). It calculates `rax+0x8` and gets `0x7cdf18`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. Before, the memory at `[rax+Node.right]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1489` and is now `0x7ff64eaa1491`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7cdf18` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 19 of 450, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1491 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1494     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8183568 (in hex `0x7cdf10`). It calculates `rax+0x10` and gets `0x7cdf20`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 50 (in hex `0x32`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1491` and is now `0x7ff64eaa1494`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7cdf20` were `0d f0 ad ba` and are now `32 00 00 00`. The lowest byte stands first. As a number that is 50 (in hex `0x32`).

#### Step 20 of 450, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1494 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1498     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff64eaa3000`. That is the address: `0x7ff64eaa3000`. That is the place that we call `Root`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is 8183568 (in hex `0x7cdf10`). Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1494` and is now `0x7ff64eaa1498`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7ff64eaa3000` (`Root`) were `00 00 00 00 00 00 00 00` and are now `10 df 7c 00 00 00 00 00`. The lowest byte stands first. As a number that is 8183568 (in hex `0x7cdf10`).

#### Step 21 of 450, line 82: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1498 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149c     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000000
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1498` and is now `0x7ff64eaa149c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 450, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149c <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149e     <Add_Node.Add_Node_…
  rbx 0x32               50                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000000    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x7ff64eaa3000` and is now `0x1`. `rip` was `0x7ff64eaa149c` and is now `0x7ff64eaa149e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 450, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149e <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149f     <Add_Node.Add_Node_…
* rbx 0x0                0                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x32` and is now `0x0`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff64eaa149e` and is now `0x7ff64eaa149f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 450, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149f <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1518     <main.main_Next+15>
  rbx 0x0                0                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff64eaa1518`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff64eaa149f` and is now `0x7ff64eaa1518`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `18 15 aa 4e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 450, line 161: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1518 <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151a     <main.main_Next+17>
* rbx 0x1                1                      r9  0x7c0070           8126576              * eflags 0x202              [ IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff64eaa1518` and is now `0x7ff64eaa151a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 450, line 162: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151a <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151d     <main.main_Next+20>
  rbx 0x1                1                      r9  0x7c0070           8126576              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `7`. Secretly it subtracts: 1 − 7 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa151a` and is now `0x7ff64eaa151d`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 450, line 163: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151d <main.main_Next+20>:    jl     0x7ff64eaa1509 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1509     <main.main_Next>
  rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa151d` and is now `0x7ff64eaa1509`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 450, line 158: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1509 <main.main_Next>:    lea    rax,[rip+0x1afc]        # 0x7ff64eaa300c <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1510     <main.main_Next+7>
  rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa300c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7cdf10` and is now `0x7ff64eaa300c`. `rip` was `0x7ff64eaa1509` and is now `0x7ff64eaa1510`. The instruction is 7 bytes long (`48 8d 05 fc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 450, line 159: `mov ecx, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1510 <main.main_Next+7>:    mov    ecx,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64eaa3010
0x7ff64eaa3010 <Numbers+4>:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1513     <main.main_Next+10>
  rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64eaa3010
0x7ff64eaa3010 <Numbers+4>:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64eaa300c` and `rbx` holds `1`. It calculates `rax+rbx*4` and gets `0x7ff64eaa3010`. That is the place that we call `Numbers+4`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `ecx`. The number is 30 (in hex `0x1e`). Before, `ecx` held `0x7c0000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7c0000` and is now `0x1e`. `rip` was `0x7ff64eaa1510` and is now `0x7ff64eaa1513`. The instruction is 3 bytes long (`8b 0c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3010` (`Numbers+4`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 30 of 450, line 160: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1513 <main.main_Next+10>:    call   0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1450     <Add_Node.Add_Node_…
  rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff64eaa1518`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff64eaa1513` and is now `0x7ff64eaa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `18 15 aa 4e f6 7f 00 00`. As a number that is `0x7ff64eaa1518`.

#### Step 31 of 450, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1451     <Add_Node.Add_Node_…
  rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff64eaa1450` and is now `0x7ff64eaa1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 32 of 450, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1451 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1453     <Add_Node.Add_Node_…
  rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1451` and is now `0x7ff64eaa1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 33 of 450, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1453 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1457     <Add_Node.Add_Node_…
  rbx 0x1                1                      r9  0x7c0070           8126576              * eflags 0x202              [ IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff64eaa1453` and is now `0x7ff64eaa1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 34 of 450, line 63: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1457 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1459     <Add_Node.Add_Node_…
* rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 30 (in hex `0x1e`). Before, `ebx` held `1`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x1` and is now `0x1e`. `rip` was `0x7ff64eaa1457` and is now `0x7ff64eaa1459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 450, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1459 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x1ba0]        # 0x7ff64eaa3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa3000` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff64eaa3000`. `rip` was `0x7ff64eaa1459` and is now `0x7ff64eaa1460`. The instruction is 7 bytes long (`4c 8d 25 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff64eaa3000`. That is the address: `0x7ff64eaa3000`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is 8183568 (in hex `0x7cdf10`). Before, `rax` held `0x7ff64eaa300c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7ff64eaa300c` and is now `0x7cdf10`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3000` (`Root`): `10 df 7c 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8183568 (in hex `0x7cdf10`).

#### Step 37 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds 8183568 (in hex `0x7cdf10`), with the number `0`. Secretly it subtracts: 8183568 − 0 = 8183568. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146a     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa146a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 450, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146d     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8183568 (in hex `0x7cdf10`). The result 8183568 (in hex `0x7cdf10`) goes into `r12`.
- **Registers:**  `r12` was `0x7ff64eaa3000` and is now `0x7cdf10`. `rip` was `0x7ff64eaa146a` and is now `0x7ff64eaa146d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 450, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1470     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576              * eflags 0x283              [ CF SF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8183568 (in hex `0x7cdf10`). It calculates `rax+0x10` and gets `0x7cdf20`. `cmp` compares `ebx`, which holds 30 (in hex `0x1e`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 30 − 50 = -20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa146d` and is now `0x7ff64eaa1470`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf20`: `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 41 of 450, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1470 <Add_Node.Add_Node_Look+16>:    jl     0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x283              [ CF SF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa1470` and is now `0x7ff64eaa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x283              [ CF SF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8183568 (in hex `0x7cdf10`). That is the address: `0x7cdf10`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x7cdf10`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7cdf10` and is now `0x0`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf10`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 43 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1478     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x246              [ PF ZF IF ]
  rcx 0x1e               30                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa1478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 450, line 75: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1478 <Add_Node.Add_Node_Make>:    mov    ecx,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa147d     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x246              [ PF ZF IF ]
* rcx 0x18               24                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000032    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** It puts the number 24 (in hex `0x18`) into `ecx`. That fills 4 bytes. Before, `ecx` held 30 (in hex `0x1e`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x1e` and is now `0x18`. `rip` was `0x7ff64eaa1478` and is now `0x7ff64eaa147d`. The instruction is 5 bytes long (`b9 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 450, line 76: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff64eaa147d <Add_Node.Add_Node_Make+5>:    call   0x7ff64eaa28f8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1482     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576              * eflags 0x206              [ PF IF ]
* rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8206384 (in hex `0x7d3830`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7d3830`. `rcx` was `0x18` and is now `0x7c0000`. `rip` was `0x7ff64eaa147d` and is now `0x7ff64eaa1482`. The instruction is 5 bytes long (`e8 76 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 450, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1482 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x7d3830
0x7d3830:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1489     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
(gdb) x/8xb 0x7d3830
0x7d3830:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206384 (in hex `0x7d3830`). That is the address: `0x7d3830`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. Before, the memory at `[rax+Node.left]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1482` and is now `0x7ff64eaa1489`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d3830` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 48 of 450, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1489 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7d3838
0x7d3838:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1491     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
(gdb) x/8xb 0x7d3838
0x7d3838:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206384 (in hex `0x7d3830`). It calculates `rax+0x8` and gets `0x7d3838`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. Before, the memory at `[rax+Node.right]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1489` and is now `0x7ff64eaa1491`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d3838` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 49 of 450, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1491 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x7d3840
0x7d3840:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1494     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
(gdb) x/4xb 0x7d3840
0x7d3840:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206384 (in hex `0x7d3830`). It calculates `rax+0x10` and gets `0x7d3840`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 30 (in hex `0x1e`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1491` and is now `0x7ff64eaa1494`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d3840` were `0d f0 ad ba` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 50 of 450, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1494 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1498     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x30    0x38    0x7d    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8183568 (in hex `0x7cdf10`). That is the address: `0x7cdf10`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is 8206384 (in hex `0x7d3830`). Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1494` and is now `0x7ff64eaa1498`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7cdf10` were `00 00 00 00 00 00 00 00` and are now `30 38 7d 00 00 00 00 00`. The lowest byte stands first. As a number that is 8206384 (in hex `0x7d3830`).

#### Step 51 of 450, line 82: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1498 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149c     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000001
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1498` and is now `0x7ff64eaa149c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 52 of 450, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149c <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149e     <Add_Node.Add_Node_…
  rbx 0x1e               30                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000001    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x7cdf10` and is now `0x1`. `rip` was `0x7ff64eaa149c` and is now `0x7ff64eaa149e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 53 of 450, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149e <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149f     <Add_Node.Add_Node_…
* rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x1e` and is now `0x1`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff64eaa149e` and is now `0x7ff64eaa149f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 54 of 450, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149f <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1518     <main.main_Next+15>
  rbx 0x1                1                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff64eaa1518`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff64eaa149f` and is now `0x7ff64eaa1518`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `18 15 aa 4e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 450, line 161: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1518 <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151a     <main.main_Next+17>
* rbx 0x2                2                      r9  0x7c0070           8126576              * eflags 0x202              [ IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x7ff64eaa1518` and is now `0x7ff64eaa151a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 450, line 162: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151a <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151d     <main.main_Next+20>
  rbx 0x2                2                      r9  0x7c0070           8126576              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `7`. Secretly it subtracts: 2 − 7 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa151a` and is now `0x7ff64eaa151d`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 450, line 163: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151d <main.main_Next+20>:    jl     0x7ff64eaa1509 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1509     <main.main_Next>
  rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa151d` and is now `0x7ff64eaa1509`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 450, line 158: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1509 <main.main_Next>:    lea    rax,[rip+0x1afc]        # 0x7ff64eaa300c <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1510     <main.main_Next+7>
  rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa300c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7d3830` and is now `0x7ff64eaa300c`. `rip` was `0x7ff64eaa1509` and is now `0x7ff64eaa1510`. The instruction is 7 bytes long (`48 8d 05 fc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 450, line 159: `mov ecx, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1510 <main.main_Next+7>:    mov    ecx,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64eaa3014
0x7ff64eaa3014 <Numbers+8>:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1513     <main.main_Next+10>
  rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
* rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64eaa3014
0x7ff64eaa3014 <Numbers+8>:    0x50    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64eaa300c` and `rbx` holds `2`. It calculates `rax+rbx*4` and gets `0x7ff64eaa3014`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `ecx`. The number is 80 (in hex `0x50`). Before, `ecx` held `0x7c0000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7c0000` and is now `0x50`. `rip` was `0x7ff64eaa1510` and is now `0x7ff64eaa1513`. The instruction is 3 bytes long (`8b 0c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3014` (`Numbers+8`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 60 of 450, line 160: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1513 <main.main_Next+10>:    call   0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1450     <Add_Node.Add_Node_…
  rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff64eaa1518`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff64eaa1513` and is now `0x7ff64eaa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `18 15 aa 4e f6 7f 00 00`. As a number that is `0x7ff64eaa1518`.

#### Step 61 of 450, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1451     <Add_Node.Add_Node_…
  rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff64eaa1450` and is now `0x7ff64eaa1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 62 of 450, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1451 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1453     <Add_Node.Add_Node_…
  rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000002
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1451` and is now `0x7ff64eaa1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 63 of 450, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1453 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1457     <Add_Node.Add_Node_…
  rbx 0x2                2                      r9  0x7c0070           8126576              * eflags 0x202              [ IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff64eaa1453` and is now `0x7ff64eaa1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 450, line 63: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1457 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1459     <Add_Node.Add_Node_…
* rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 80 (in hex `0x50`). Before, `ebx` held `2`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x50`. `rip` was `0x7ff64eaa1457` and is now `0x7ff64eaa1459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 450, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1459 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x1ba0]        # 0x7ff64eaa3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa3000` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff64eaa3000`. `rip` was `0x7ff64eaa1459` and is now `0x7ff64eaa1460`. The instruction is 7 bytes long (`4c 8d 25 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff64eaa3000`. That is the address: `0x7ff64eaa3000`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is 8183568 (in hex `0x7cdf10`). Before, `rax` held `0x7ff64eaa300c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7ff64eaa300c` and is now `0x7cdf10`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3000` (`Root`): `10 df 7c 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8183568 (in hex `0x7cdf10`).

#### Step 67 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds 8183568 (in hex `0x7cdf10`), with the number `0`. Secretly it subtracts: 8183568 − 0 = 8183568. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146a     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa146a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 450, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146d     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8183568 (in hex `0x7cdf10`). The result 8183568 (in hex `0x7cdf10`) goes into `r12`.
- **Registers:**  `r12` was `0x7ff64eaa3000` and is now `0x7cdf10`. `rip` was `0x7ff64eaa146a` and is now `0x7ff64eaa146d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 450, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1470     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576              * eflags 0x216              [ PF AF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8183568 (in hex `0x7cdf10`). It calculates `rax+0x10` and gets `0x7cdf20`. `cmp` compares `ebx`, which holds 80 (in hex `0x50`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 80 − 50 = 30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa146d` and is now `0x7ff64eaa1470`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf20`: `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 71 of 450, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1470 <Add_Node.Add_Node_Look+16>:    jl     0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1472     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1470` and is now `0x7ff64eaa1472`. The instruction is 2 bytes long (`7c ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 450, line 72: `lea r12, [rax+Node.right]`

*take the larger side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1472 <Add_Node.Add_Node_Look+18>:    lea    r12,[rax+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1476     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8183568 (in hex `0x7cdf10`). The result 8183576 (in hex `0x7cdf18`) goes into `r12`.
- **Registers:**  `r12` was `0x7cdf10` and is now `0x7cdf18`. `rip` was `0x7ff64eaa1472` and is now `0x7ff64eaa1476`. The instruction is 4 bytes long (`4c 8d 60 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 450, line 73: `jmp .Add_Node_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1476 <Add_Node.Add_Node_Look+22>:    jmp    0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** This jump asks nothing. It always goes to `.Add_Node_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff64eaa1476` and is now `0x7ff64eaa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7cdf18
0x7cdf18:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf18
0x7cdf18:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8183576 (in hex `0x7cdf18`). That is the address: `0x7cdf18`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x7cdf10`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7cdf10` and is now `0x0`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf18`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 75 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576              * eflags 0x246              [ PF ZF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1478     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x246              [ PF ZF IF ]
  rcx 0x50               80                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa1478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 450, line 75: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1478 <Add_Node.Add_Node_Make>:    mov    ecx,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa147d     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x246              [ PF ZF IF ]
* rcx 0x18               24                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x000000000000001e    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** It puts the number 24 (in hex `0x18`) into `ecx`. That fills 4 bytes. Before, `ecx` held 80 (in hex `0x50`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x50` and is now `0x18`. `rip` was `0x7ff64eaa1478` and is now `0x7ff64eaa147d`. The instruction is 5 bytes long (`b9 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 450, line 76: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff64eaa147d <Add_Node.Add_Node_Make+5>:    call   0x7ff64eaa28f8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1482     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576              * eflags 0x206              [ PF IF ]
* rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8206464 (in hex `0x7d3880`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7d3880`. `rcx` was `0x18` and is now `0x7c0000`. `rip` was `0x7ff64eaa147d` and is now `0x7ff64eaa1482`. The instruction is 5 bytes long (`e8 76 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 450, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1482 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x7d3880
0x7d3880:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1489     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
(gdb) x/8xb 0x7d3880
0x7d3880:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206464 (in hex `0x7d3880`). That is the address: `0x7d3880`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. Before, the memory at `[rax+Node.left]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1482` and is now `0x7ff64eaa1489`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d3880` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 80 of 450, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1489 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7d3888
0x7d3888:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1491     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
(gdb) x/8xb 0x7d3888
0x7d3888:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206464 (in hex `0x7d3880`). It calculates `rax+0x8` and gets `0x7d3888`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. Before, the memory at `[rax+Node.right]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1489` and is now `0x7ff64eaa1491`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d3888` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 81 of 450, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1491 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x7d3890
0x7d3890:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1494     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
(gdb) x/4xb 0x7d3890
0x7d3890:    0x50    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206464 (in hex `0x7d3880`). It calculates `rax+0x10` and gets `0x7d3890`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 80 (in hex `0x50`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1491` and is now `0x7ff64eaa1494`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d3890` were `0d f0 ad ba` and are now `50 00 00 00`. The lowest byte stands first. As a number that is 80 (in hex `0x50`).

#### Step 82 of 450, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1494 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x7cdf18
0x7cdf18:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1498     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf18
0x7cdf18:    0x80    0x38    0x7d    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8183576 (in hex `0x7cdf18`). That is the address: `0x7cdf18`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is 8206464 (in hex `0x7d3880`). Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1494` and is now `0x7ff64eaa1498`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7cdf18` were `00 00 00 00 00 00 00 00` and are now `80 38 7d 00 00 00 00 00`. The lowest byte stands first. As a number that is 8206464 (in hex `0x7d3880`).

#### Step 83 of 450, line 82: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1498 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149c     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf18           8183576                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000002
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1498` and is now `0x7ff64eaa149c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 84 of 450, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149c <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149e     <Add_Node.Add_Node_…
  rbx 0x50               80                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000002    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x7cdf18` and is now `0x1`. `rip` was `0x7ff64eaa149c` and is now `0x7ff64eaa149e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 85 of 450, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149e <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149f     <Add_Node.Add_Node_…
* rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x50` and is now `0x2`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff64eaa149e` and is now `0x7ff64eaa149f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 86 of 450, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149f <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1518     <main.main_Next+15>
  rbx 0x2                2                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff64eaa1518`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff64eaa149f` and is now `0x7ff64eaa1518`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `18 15 aa 4e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 87 of 450, line 161: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1518 <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151a     <main.main_Next+17>
* rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x7ff64eaa1518` and is now `0x7ff64eaa151a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 450, line 162: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151a <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151d     <main.main_Next+20>
  rbx 0x3                3                      r9  0x7c0070           8126576              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `7`. Secretly it subtracts: 3 − 7 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa151a` and is now `0x7ff64eaa151d`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 450, line 163: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151d <main.main_Next+20>:    jl     0x7ff64eaa1509 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7d3880           8206464                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1509     <main.main_Next>
  rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa151d` and is now `0x7ff64eaa1509`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 450, line 158: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1509 <main.main_Next>:    lea    rax,[rip+0x1afc]        # 0x7ff64eaa300c <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1510     <main.main_Next+7>
  rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa300c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7d3880` and is now `0x7ff64eaa300c`. `rip` was `0x7ff64eaa1509` and is now `0x7ff64eaa1510`. The instruction is 7 bytes long (`48 8d 05 fc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 450, line 159: `mov ecx, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1510 <main.main_Next+7>:    mov    ecx,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64eaa3018
0x7ff64eaa3018 <Numbers+12>:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1513     <main.main_Next+10>
  rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
* rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64eaa3018
0x7ff64eaa3018 <Numbers+12>:    0x14    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64eaa300c` and `rbx` holds `3`. It calculates `rax+rbx*4` and gets `0x7ff64eaa3018`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `ecx`. The number is 20 (in hex `0x14`). Before, `ecx` held `0x7c0000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7c0000` and is now `0x14`. `rip` was `0x7ff64eaa1510` and is now `0x7ff64eaa1513`. The instruction is 3 bytes long (`8b 0c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3018` (`Numbers+12`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 92 of 450, line 160: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1513 <main.main_Next+10>:    call   0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1450     <Add_Node.Add_Node_…
  rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff64eaa1518`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff64eaa1513` and is now `0x7ff64eaa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `18 15 aa 4e f6 7f 00 00`. As a number that is `0x7ff64eaa1518`.

#### Step 93 of 450, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1451     <Add_Node.Add_Node_…
  rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff64eaa1450` and is now `0x7ff64eaa1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 94 of 450, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1451 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1453     <Add_Node.Add_Node_…
  rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000003
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1451` and is now `0x7ff64eaa1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 95 of 450, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1453 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1457     <Add_Node.Add_Node_…
  rbx 0x3                3                      r9  0x7c0070           8126576              * eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff64eaa1453` and is now `0x7ff64eaa1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 96 of 450, line 63: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1457 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1459     <Add_Node.Add_Node_…
* rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 20 (in hex `0x14`). Before, `ebx` held `3`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x3` and is now `0x14`. `rip` was `0x7ff64eaa1457` and is now `0x7ff64eaa1459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 450, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1459 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x1ba0]        # 0x7ff64eaa3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa3000` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff64eaa3000`. `rip` was `0x7ff64eaa1459` and is now `0x7ff64eaa1460`. The instruction is 7 bytes long (`4c 8d 25 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff64eaa3000`. That is the address: `0x7ff64eaa3000`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is 8183568 (in hex `0x7cdf10`). Before, `rax` held `0x7ff64eaa300c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7ff64eaa300c` and is now `0x7cdf10`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3000` (`Root`): `10 df 7c 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8183568 (in hex `0x7cdf10`).

#### Step 99 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds 8183568 (in hex `0x7cdf10`), with the number `0`. Secretly it subtracts: 8183568 − 0 = 8183568. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146a     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa146a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 450, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146d     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8183568 (in hex `0x7cdf10`). The result 8183568 (in hex `0x7cdf10`) goes into `r12`.
- **Registers:**  `r12` was `0x7ff64eaa3000` and is now `0x7cdf10`. `rip` was `0x7ff64eaa146a` and is now `0x7ff64eaa146d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 450, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1470     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8183568 (in hex `0x7cdf10`). It calculates `rax+0x10` and gets `0x7cdf20`. `cmp` compares `ebx`, which holds 20 (in hex `0x14`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 20 − 50 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa146d` and is now `0x7ff64eaa1470`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf20`: `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 103 of 450, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1470 <Add_Node.Add_Node_Look+16>:    jl     0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x287              [ CF PF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa1470` and is now `0x7ff64eaa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x30    0x38    0x7d    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x287              [ CF PF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x30    0x38    0x7d    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8183568 (in hex `0x7cdf10`). That is the address: `0x7cdf10`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is 8206384 (in hex `0x7d3830`). Before, `rax` held `0x7cdf10`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7cdf10` and is now `0x7d3830`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf10`: `30 38 7d 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8206384 (in hex `0x7d3830`).

#### Step 105 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576              * eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds 8206384 (in hex `0x7d3830`), with the number `0`. Secretly it subtracts: 8206384 − 0 = 8206384. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146a     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa146a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 450, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146d     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8206384 (in hex `0x7d3830`). The result 8206384 (in hex `0x7d3830`) goes into `r12`.
- **Registers:**  `r12` was `0x7cdf10` and is now `0x7d3830`. `rip` was `0x7ff64eaa146a` and is now `0x7ff64eaa146d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 450, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x7d3840
0x7d3840:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1470     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576              * eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/4xb 0x7d3840
0x7d3840:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206384 (in hex `0x7d3830`). It calculates `rax+0x10` and gets `0x7d3840`. `cmp` compares `ebx`, which holds 20 (in hex `0x14`), with the memory at `[rax+Node.number]`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 20 − 30 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa146d` and is now `0x7ff64eaa1470`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7d3840`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 109 of 450, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1470 <Add_Node.Add_Node_Look+16>:    jl     0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa1470` and is now `0x7ff64eaa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7d3830
0x7d3830:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x297              [ CF PF AF SF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/8xb 0x7d3830
0x7d3830:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8206384 (in hex `0x7d3830`). That is the address: `0x7d3830`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x7d3830`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7d3830` and is now `0x0`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7d3830`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 111 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576              * eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1478     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x246              [ PF ZF IF ]
  rcx 0x14               20                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa1478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 450, line 75: `mov ecx, Node_size`

*load the size of one node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1478 <Add_Node.Add_Node_Make>:    mov    ecx,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa147d     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x246              [ PF ZF IF ]
* rcx 0x18               24                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000050    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It puts the number 24 (in hex `0x18`) into `ecx`. That fills 4 bytes. Before, `ecx` held 20 (in hex `0x14`). That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x14` and is now `0x18`. `rip` was `0x7ff64eaa1478` and is now `0x7ff64eaa147d`. The instruction is 5 bytes long (`b9 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 450, line 76: `call malloc`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x7ff64eaa147d <Add_Node.Add_Node_Make+5>:    call   0x7ff64eaa28f8 <malloc>
(gdb) nexti
(gdb) info registers
* rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1482     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576              * eflags 0x206              [ PF IF ]
* rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
```

- **What:** It calls a function that we did not write: `malloc`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 8206544 (in hex `0x7d38d0`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7d38d0`. `rcx` was `0x18` and is now `0x7c0000`. `rip` was `0x7ff64eaa147d` and is now `0x7ff64eaa1482`. The instruction is 5 bytes long (`e8 76 14 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 115 of 450, line 77: `mov qword [rax+Node.left], 0`

*nothing on the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1482 <Add_Node.Add_Node_Make+10>:    mov    QWORD PTR [rax],0x0
(gdb) x/8xb 0x7d38d0
0x7d38d0:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1489     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/8xb 0x7d38d0
0x7d38d0:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206544 (in hex `0x7d38d0`). That is the address: `0x7d38d0`. It puts the number `0` into the memory at `[rax+Node.left]`. That fills 8 bytes. Before, the memory at `[rax+Node.left]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1482` and is now `0x7ff64eaa1489`. The instruction is 7 bytes long (`48 c7 00 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d38d0` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 116 of 450, line 78: `mov qword [rax+Node.right], 0`

*nothing on the larger side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1489 <Add_Node.Add_Node_Make+17>:    mov    QWORD PTR [rax+0x8],0x0
(gdb) x/8xb 0x7d38d8
0x7d38d8:    0x0d    0xf0    0xad    0xba    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1491     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/8xb 0x7d38d8
0x7d38d8:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206544 (in hex `0x7d38d0`). It calculates `rax+0x8` and gets `0x7d38d8`. It puts the number `0` into the memory at `[rax+Node.right]`. That fills 8 bytes. Before, the memory at `[rax+Node.right]` held `0xbaadf00dbaadf00d`. That old number is gone now.
- **Registers:**  `rip` was `0x7ff64eaa1489` and is now `0x7ff64eaa1491`. The instruction is 8 bytes long (`48 c7 40 08 00 00 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d38d8` were `0d f0 ad ba 0d f0 ad ba` and are now `00 00 00 00 00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 117 of 450, line 79: `mov [rax+Node.number], ebx`

*store the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1491 <Add_Node.Add_Node_Make+25>:    mov    DWORD PTR [rax+0x10],ebx
(gdb) x/4xb 0x7d38e0
0x7d38e0:    0x0d    0xf0    0xad    0xba
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1494     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/4xb 0x7d38e0
0x7d38e0:    0x14    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206544 (in hex `0x7d38d0`). It calculates `rax+0x10` and gets `0x7d38e0`. It copies 4 bytes from `ebx` into the memory at `[rax+Node.number]`. The number is 20 (in hex `0x14`). Before, the memory at `[rax+Node.number]` held `0xbaadf00d`. That old number is gone now. `ebx` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1491` and is now `0x7ff64eaa1494`. The instruction is 3 bytes long (`89 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d38e0` were `0d f0 ad ba` and are now `14 00 00 00`. The lowest byte stands first. As a number that is 20 (in hex `0x14`).

#### Step 118 of 450, line 80: `mov [r12], rax`

*hang it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1494 <Add_Node.Add_Node_Make+28>:    mov    QWORD PTR [r12],rax
(gdb) x/8xb 0x7d3830
0x7d3830:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1498     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
(gdb) x/8xb 0x7d3830
0x7d3830:    0xd0    0x38    0x7d    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8206384 (in hex `0x7d3830`). That is the address: `0x7d3830`. It copies 8 bytes from `rax` into the memory at `[r12]`. The number is 8206544 (in hex `0x7d38d0`). Before, the memory at `[r12]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x7ff64eaa1494` and is now `0x7ff64eaa1498`. The instruction is 4 bytes long (`49 89 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x7d3830` were `00 00 00 00 00 00 00 00` and are now `d0 38 7d 00 00 00 00 00`. The lowest byte stands first. As a number that is 8206544 (in hex `0x7d38d0`).

#### Step 119 of 450, line 82: `add rsp, 40`

*release the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1498 <Add_Node.Add_Node_Pop_Registers>:    add    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149c     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000003
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** `rsp` held 6290976 (in hex `0x5ffe20`). The processor calculates 6290976 + 40 = 6291016 and puts the result into `rsp`. It gives 40 bytes of the stack back.
- **Registers:**  `rsp` was `0x5ffe20` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1498` and is now `0x7ff64eaa149c`. The instruction is 4 bytes long (`48 83 c4 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 120 of 450, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149c <Add_Node.Add_Node_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149e     <Add_Node.Add_Node_…
  rbx 0x14               20                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000003    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `1`. Then `rsp` becomes 8 larger: `0x5ffe48` becomes `0x5ffe50`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `r12` was `0x7d3830` and is now `0x1`. `rip` was `0x7ff64eaa149c` and is now `0x7ff64eaa149e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 121 of 450, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149e <Add_Node.Add_Node_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa149f     <Add_Node.Add_Node_…
* rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x5ffe50` becomes `0x5ffe58`.
- **Registers:**  `rbx` was `0x14` and is now `0x3`. `rsp` was `0x5ffe50` and is now `0x5ffe58`. `rip` was `0x7ff64eaa149e` and is now `0x7ff64eaa149f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe50`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 122 of 450, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff64eaa149f <Add_Node.Add_Node_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1518     <main.main_Next+15>
  rbx 0x3                3                      r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff64eaa1518`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe60`. `rip` was `0x7ff64eaa149f` and is now `0x7ff64eaa1518`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe58`. There stood `18 15 aa 4e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 123 of 450, line 161: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1518 <main.main_Next+15>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151a     <main.main_Next+17>
* rbx 0x4                4                      r9  0x7c0070           8126576              * eflags 0x202              [ IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x7ff64eaa1518` and is now `0x7ff64eaa151a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 450, line 162: `cmp ebx, 7`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151a <main.main_Next+17>:    cmp    ebx,0x7
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa151d     <main.main_Next+20>
  rbx 0x4                4                      r9  0x7c0070           8126576              * eflags 0x293              [ CF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `7`. Secretly it subtracts: 4 − 7 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa151a` and is now `0x7ff64eaa151d`. The instruction is 3 bytes long (`83 fb 07`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 450, line 163: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff64eaa151d <main.main_Next+20>:    jl     0x7ff64eaa1509 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7d38d0           8206544                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1509     <main.main_Next>
  rbx 0x4                4                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa151d` and is now `0x7ff64eaa1509`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 450, line 158: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1509 <main.main_Next>:    lea    rax,[rip+0x1afc]        # 0x7ff64eaa300c <Numbers>
(gdb) stepi
(gdb) info registers
* rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1510     <main.main_Next+7>
  rbx 0x4                4                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x7c0000           8126464                r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa300c` goes into `rax`. This is the address of `Numbers`.
- **Registers:**  `rax` was `0x7d38d0` and is now `0x7ff64eaa300c`. `rip` was `0x7ff64eaa1509` and is now `0x7ff64eaa1510`. The instruction is 7 bytes long (`48 8d 05 fc 1a 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 450, line 159: `mov ecx, [rax+rbx*4]`

*load one number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1510 <main.main_Next+7>:    mov    ecx,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x7ff64eaa301c
0x7ff64eaa301c <Numbers+16>:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1513     <main.main_Next+10>
  rbx 0x4                4                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
* rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe60           0x5ffe60               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
(gdb) x/4xb 0x7ff64eaa301c
0x7ff64eaa301c <Numbers+16>:    0x28    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff64eaa300c` and `rbx` holds `4`. It calculates `rax+rbx*4` and gets `0x7ff64eaa301c`. That is the place that we call `Numbers+16`. It copies 4 bytes from the memory at `[rax+rbx*4]` into `ecx`. The number is 40 (in hex `0x28`). Before, `ecx` held `0x7c0000`. That old number is gone now. The memory at `[rax+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x7c0000` and is now `0x28`. `rip` was `0x7ff64eaa1510` and is now `0x7ff64eaa1513`. The instruction is 3 bytes long (`8b 0c 98`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa301c` (`Numbers+16`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 128 of 450, line 160: `call Add_Node`

*put it into the tree*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1513 <main.main_Next+10>:    call   0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1450     <Add_Node.Add_Node_…
  rbx 0x4                4                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe58           0x5ffe58               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
0x5ffe88:    0x00007ff64eaa10c9    0x00007ff600000002
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff64eaa1518`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Node`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe60` and is now `0x5ffe58`. `rip` was `0x7ff64eaa1513` and is now `0x7ff64eaa1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe58`, holds `18 15 aa 4e f6 7f 00 00`. As a number that is `0x7ff64eaa1518`.

#### Step 129 of 450, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1450 <Add_Node.Add_Node_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1451     <Add_Node.Add_Node_…
  rbx 0x4                4                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x00007ff64eaa7040
0x5ffe80:    0x00007ff64eaa7040    0x00007ff64eaa10c9
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe58` becomes `0x5ffe50`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe58` and is now `0x5ffe50`. `rip` was `0x7ff64eaa1450` and is now `0x7ff64eaa1451`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe50`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

#### Step 130 of 450, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1451 <Add_Node.Add_Node_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1453     <Add_Node.Add_Node_…
  rbx 0x4                4                      r9  0x7c0070           8126576                eflags 0x293              [ CF AF SF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x0000000000000001    0x0000000000000004
0x5ffe58:    0x00007ff64eaa1518    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x00007ff64eaa7040    0x00007ff64eaa7040
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe50` becomes `0x5ffe48`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff64eaa1451` and is now `0x7ff64eaa1453`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 131 of 450, line 62: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1453 <Add_Node.Add_Node_Push_Registers+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1457     <Add_Node.Add_Node_…
  rbx 0x4                4                      r9  0x7c0070           8126576              * eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `rsp` held 6291016 (in hex `0x5ffe48`). The processor calculates 6291016 − 40 = 6290976 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe20`. `rip` was `0x7ff64eaa1453` and is now `0x7ff64eaa1457`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 132 of 450, line 63: `mov ebx, ecx`

*keep the number*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1457 <Add_Node.Add_Node_Push_Registers+7>:    mov    ebx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1459     <Add_Node.Add_Node_…
* rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** It copies 4 bytes from `ecx` into `ebx`. The number is 40 (in hex `0x28`). Before, `ebx` held `4`. That old number is gone now. `ecx` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x4` and is now `0x28`. `rip` was `0x7ff64eaa1457` and is now `0x7ff64eaa1459`. The instruction is 2 bytes long (`89 cb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 450, line 64: `lea r12, [Root]`

*begin at the root*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1459 <Add_Node.Add_Node_Push_Registers+9>:    lea    r12,[rip+0x1ba0]        # 0x7ff64eaa3000 <__data_start__>
(gdb) stepi
(gdb) info registers
  rax 0x7ff64eaa300c     140695858458636        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff64eaa3000` goes into `r12`. This is the address of `Root`.
- **Registers:**  `r12` was `0x1` and is now `0x7ff64eaa3000`. `rip` was `0x7ff64eaa1459` and is now `0x7ff64eaa1460`. The instruction is 7 bytes long (`4c 8d 25 a0 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
(gdb) x/8xb 0x7ff64eaa3000
0x7ff64eaa3000 <__data_start__>:    0x10    0xdf    0x7c    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x7ff64eaa3000`. That is the address: `0x7ff64eaa3000`. That is the place that we call `Root`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is 8183568 (in hex `0x7cdf10`). Before, `rax` held `0x7ff64eaa300c`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7ff64eaa300c` and is now `0x7cdf10`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff64eaa3000` (`Root`): `10 df 7c 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8183568 (in hex `0x7cdf10`).

#### Step 135 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds 8183568 (in hex `0x7cdf10`), with the number `0`. Secretly it subtracts: 8183568 − 0 = 8183568. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146a     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff64eaa3000     140695858458624        ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa146a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 450, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146d     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x202              [ IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8183568 (in hex `0x7cdf10`). The result 8183568 (in hex `0x7cdf10`) goes into `r12`.
- **Registers:**  `r12` was `0x7ff64eaa3000` and is now `0x7cdf10`. `rip` was `0x7ff64eaa146a` and is now `0x7ff64eaa146d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 450, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1470     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576              * eflags 0x287              [ CF PF SF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
(gdb) x/4xb 0x7cdf20
0x7cdf20:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8183568 (in hex `0x7cdf10`). It calculates `rax+0x10` and gets `0x7cdf20`. `cmp` compares `ebx`, which holds 40 (in hex `0x28`), with the memory at `[rax+Node.number]`, which holds 50 (in hex `0x32`). Secretly it subtracts: 40 − 50 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa146d` and is now `0x7ff64eaa1470`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf20`: `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 139 of 450, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1470 <Add_Node.Add_Node_Look+16>:    jl     0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7cdf10           8183568                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x287              [ CF PF SF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Look`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff64eaa1470` and is now `0x7ff64eaa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 140 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x30    0x38    0x7d    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x287              [ CF PF SF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
(gdb) x/8xb 0x7cdf10
0x7cdf10:    0x30    0x38    0x7d    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8183568 (in hex `0x7cdf10`). That is the address: `0x7cdf10`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is 8206384 (in hex `0x7d3830`). Before, `rax` held `0x7cdf10`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7cdf10` and is now `0x7d3830`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7cdf10`: `30 38 7d 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8206384 (in hex `0x7d3830`).

#### Step 141 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576              * eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds 8206384 (in hex `0x7d3830`), with the number `0`. Secretly it subtracts: 8206384 − 0 = 8206384. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146a     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7cdf10           8183568                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa146a`. The instruction is 2 bytes long (`74 0e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 450, line 69: `lea r12, [rax+Node.left]`

*expect the smaller side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146a <Add_Node.Add_Node_Look+10>:    lea    r12,[rax]
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa146d     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x206              [ PF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8206384 (in hex `0x7d3830`). The result 8206384 (in hex `0x7d3830`) goes into `r12`.
- **Registers:**  `r12` was `0x7cdf10` and is now `0x7d3830`. `rip` was `0x7ff64eaa146a` and is now `0x7ff64eaa146d`. The instruction is 3 bytes long (`4c 8d 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 450, line 70: `cmp ebx, [rax+Node.number]`

*compare both numbers*

```text
(gdb) x/i $rip
=> 0x7ff64eaa146d <Add_Node.Add_Node_Look+13>:    cmp    ebx,DWORD PTR [rax+0x10]
(gdb) x/4xb 0x7d3840
0x7d3840:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1470     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576              * eflags 0x216              [ PF AF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
(gdb) x/4xb 0x7d3840
0x7d3840:    0x1e    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds 8206384 (in hex `0x7d3830`). It calculates `rax+0x10` and gets `0x7d3840`. `cmp` compares `ebx`, which holds 40 (in hex `0x28`), with the memory at `[rax+Node.number]`, which holds 30 (in hex `0x1e`). Secretly it subtracts: 40 − 30 = 10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa146d` and is now `0x7ff64eaa1470`. The instruction is 3 bytes long (`3b 58 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7d3840`: `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 145 of 450, line 71: `jl .Add_Node_Look`

*it is smaller, go there*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1470 <Add_Node.Add_Node_Look+16>:    jl     0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1472     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3830           8206384                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff64eaa1470` and is now `0x7ff64eaa1472`. The instruction is 2 bytes long (`7c ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 450, line 72: `lea r12, [rax+Node.right]`

*take the larger side*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1472 <Add_Node.Add_Node_Look+18>:    lea    r12,[rax+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1476     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                    * r12 0x7d3838           8206392                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rax` holds 8206384 (in hex `0x7d3830`). The result 8206392 (in hex `0x7d3838`) goes into `r12`.
- **Registers:**  `r12` was `0x7d3830` and is now `0x7d3838`. `rip` was `0x7ff64eaa1472` and is now `0x7ff64eaa1476`. The instruction is 4 bytes long (`4c 8d 60 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 450, line 73: `jmp .Add_Node_Look`

*look again*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1476 <Add_Node.Add_Node_Look+22>:    jmp    0x7ff64eaa1460 <Add_Node.Add_Node_Look>
(gdb) stepi
(gdb) info registers
  rax 0x7d3830           8206384                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1460     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3838           8206392                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** This jump asks nothing. It always goes to `.Add_Node_Look`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff64eaa1476` and is now `0x7ff64eaa1460`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 450, line 66: `mov rax, [r12]`

*load address of the node*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1460 <Add_Node.Add_Node_Look>:    mov    rax,QWORD PTR [r12]
(gdb) x/8xb 0x7d3838
0x7d3838:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1464     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x216              [ PF AF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3838           8206392                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
(gdb) x/8xb 0x7d3838
0x7d3838:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds 8206392 (in hex `0x7d3838`). That is the address: `0x7d3838`. It copies 8 bytes from the memory at `[r12]` into `rax`. The number is `0`. Before, `rax` held `0x7d3830`. That old number is gone now. The memory at `[r12]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x7d3830` and is now `0x0`. `rip` was `0x7ff64eaa1460` and is now `0x7ff64eaa1464`. The instruction is 4 bytes long (`49 8b 04 24`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7d3838`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 149 of 450, line 67: `cmp rax, 0`

*is this place free?*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1464 <Add_Node.Add_Node_Look+4>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1468     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576              * eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3838           8206392                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** `cmp` compares `rax`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff64eaa1464` and is now `0x7ff64eaa1468`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 150 of 450, line 68: `je .Add_Node_Make`

*yes, the number belongs here*

```text
(gdb) x/i $rip
=> 0x7ff64eaa1468 <Add_Node.Add_Node_Look+8>:    je     0x7ff64eaa1478 <Add_Node.Add_Node_Make>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff64eaa1478     <Add_Node.Add_Node_…
  rbx 0x28               40                     r9  0x7c0070           8126576                eflags 0x246              [ PF ZF IF ]
  rcx 0x28               40                     r10 0x1                1                      cs     0x33               51
  rdx 0x10000            65536                  r11 0x1                1                      ss     0x2b               43
  rsi 0x1                1                      r12 0x7d3838           8206392                ds     0x2b               43
  rdi 0x3d               61                     r13 0x7cded0           8183504                es     0x2b               43
  rbp 0x7ff64eaa7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe20           0x5ffe20               r15 0x7cde50           8183376                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe20:    0x0000000000000014    0x00000000005ffe90
0x5ffe30:    0x00007ffd15fe98c0    0x00000000005ffe90
0x5ffe40:    0x000000000000003d    0x0000000000000001
0x5ffe50:    0x0000000000000004    0x00007ff64eaa1518
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Node_Make`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff64eaa1468` and is now `0x7ff64eaa1478`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `hash.asm`: the source code

```nasm
;
; FILE: hash.asm
;
; DESCRIPTION:
; Turns words into places of a table.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Word_0:
  db        "key", 0                                            ; word 0
Word_1:
  db        "lamp", 0                                           ; word 1
Word_2:
  db        "door", 0                                           ; word 2
Word_3:
  db        "card", 0                                           ; word 3
Words:
  dq        Word_0, Word_1, Word_2, Word_3                      ; addresses of all words
Text:
  db        "%-5s %08X  place %d", 10, 0                        ; line for one word

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Makes a number out of a text.
;
; @details Each letter changes the whole number.
;
; @param   rcx  address of the text
; @retval  eax  the number
;
Hash:
.Hash_Start:
  mov       eax, 5381                                           ; begin with any number
.Hash_Next:
  movzx     r10d, byte [rcx]                                    ; load one letter
  cmp       r10d, 0                                             ; is this the end?
  je        .Hash_Done                                          ; yes, stop
  imul      eax, eax, 33                                        ; mix the bits
  add       eax, r10d                                           ; add the letter
  inc       rcx                                                 ; go to the next one
  jmp       .Hash_Next                                          ; repeat
.Hash_Done:
  ret                                                           ; return to caller

;
; @brief   Shows the number and the place of four words.
;
; @details The table has 8 places. So the lowest 3 bits are enough.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 40                                             ; reserve space on the stack
  xor       ebx, ebx                                            ; begin with word 0
.main_Next:
  lea       rax, [Words]                                        ; load address of the list
  mov       r12, [rax+rbx*8]                                    ; load address of one word
  mov       rcx, r12                                            ; load it as the parameter
  call      Hash                                                ; make a number
  mov       rdx, r12                                            ; load address of the word
  mov       r8d, eax                                            ; load the number
  mov       r9d, eax                                            ; load it again
  and       r9d, 7                                              ; keep the lowest 3 bits
  lea       rcx, [Text]                                         ; load address of the line
  call      printf                                              ; show it
  inc       ebx                                                 ; go to the next word
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 40                                             ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Windows
```

Every line in words:

| **Line** | **Code**                            | **What it does**                                             |
| -------- | ----------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                       | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `extern printf`                     | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                       | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                     | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Word_0:`                           | A name for the memory that follows. In the code, `Word_0` is the address of its first byte, and `[Word_0]` is what lies there. |
| 24       | `db "key", 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 25       | `Word_1:`                           | A name for the memory that follows. In the code, `Word_1` is the address of its first byte, and `[Word_1]` is what lies there. |
| 26       | `db "lamp", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 27       | `Word_2:`                           | A name for the memory that follows. In the code, `Word_2` is the address of its first byte, and `[Word_2]` is what lies there. |
| 28       | `db "door", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 29       | `Word_3:`                           | A name for the memory that follows. In the code, `Word_3` is the address of its first byte, and `[Word_3]` is what lies there. |
| 30       | `db "card", 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Words:`                            | A name for the memory that follows. In the code, `Words` is the address of its first byte, and `[Words]` is what lies there. |
| 32       | `dq Word_0, Word_1, Word_2, Word_3` | It writes 4 numbers into memory. `dq` means 8 bytes for each number. |
| 33       | `Text:`                             | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 34       | `db "%-5s %08X place %d", 10, 0`    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 40       | `section .text`                     | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 50       | `Hash:`                             | The function `Hash` begins here. What it does: Makes a number out of a text. |
| 51       | `.Hash_Start:`                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hash_Start`. |
| 52       | `mov eax, 5381`                     | It puts the number 5381 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 53       | `.Hash_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hash_Next`. |
| 54       | `movzx r10d, byte [rcx]`            | It copies the number in memory at the address in `rcx` (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 55       | `cmp r10d, 0`                       | It compares the number in `r10d` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 56       | `je .Hash_Done`                     | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Hash_Done`. If no, it simply goes on with the next line. |
| 57       | `imul eax, eax, 33`                 | It multiplies the number in `eax` by 33 and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 58       | `add eax, r10d`                     | It adds the number in `r10d` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 59       | `inc rcx`                           | It adds 1 to `rcx` (8 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 60       | `jmp .Hash_Next`                    | It jumps to `.Hash_Next`, always, without a question. The program goes on there. No flag changes. |
| 61       | `.Hash_Done:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hash_Done`. |
| 62       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 72       | `main:`                             | The function `main` begins here. What it does: Shows the number and the place of four words. |
| 73       | `.main_Push_Registers:`             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 74       | `push rbx`                          | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 75       | `push r12`                          | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 76       | `sub rsp, 40`                       | It makes `rsp` 40 smaller. That takes 40 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 77       | `xor ebx, ebx`                      | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 78       | `.main_Next:`                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 79       | `lea rax, [Words]`                  | It works out the address of `Words` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov r12, [rax+rbx*8]`              | It goes to the memory at the address in `rax` plus `rbx` times 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 81       | `mov rcx, r12`                      | It copies the number in `r12` into `rcx`. `r12` keeps its number, the old number in `rcx` is gone. No flag changes. |
| 82       | `call Hash`                         | It calls the function `Hash`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Hash`. When `Hash` is done, its `ret` comes back to the next line. What `Hash` does: Makes a number out of a text. |
| 83       | `mov rdx, r12`                      | It copies the number in `r12` into `rdx`. `r12` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 84       | `mov r8d, eax`                      | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 85       | `mov r9d, eax`                      | It copies the number in `eax` into `r9d`. `eax` keeps its number, the old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 86       | `and r9d, 7`                        | It keeps the bits of `r9d` where the number 7 also has a 1, and sets all others to 0. Writing to `r9d` sets the upper half of `r9` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 87       | `lea rcx, [Text]`                   | It works out the address of `Text` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `call printf`                       | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. |
| 89       | `inc ebx`                           | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 90       | `cmp ebx, 4`                        | It compares the number in `ebx` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 91       | `jl .main_Next`                     | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 92       | `.main_Pop_Registers:`              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 93       | `xor eax, eax`                      | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 94       | `add rsp, 40`                       | It adds 40 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 95       | `pop r12`                           | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 96       | `pop rbx`                           | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 97       | `ret`                               | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |

## `hash` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```powershell
PS> cd C:\AFZWE\WEEK056
PS> nasm -f win64 hash.asm
PS> gcc hash.obj -o hash.exe
PS> gdb -q .\hash.exe
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00007ff66e8a146b in main ()
(gdb) x/i $rip
=> 0x7ff66e8a146b <main>:    push   rbx
```

`gdb` writes some more lines in between. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `C:\AFZWE` this one line does the same:

```powershell
PS> .\step.ps1 56 hash
```

#### Step 1 of 186, line 74: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x7ff66e8a146b <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a7170     140696393249136        r8  0x6f6d60           7302496              * rip    0x7ff66e8a146c     <main+1>
  rbx 0x7ff66e8a7040     140696393248832        r9  0x6f2db8           7286200                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe80           0x5ffe80               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
0x5ffe90:    0x00007ff600000002    0x00007ff600000002
0x5ffea0:    0x00007ffd15fe9e20    0x00007ff66e8a14c0
0x5ffeb0:    0x00000000005ffedc    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe88` becomes `0x5ffe80`. Then the number `0x7ff66e8a7040` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe88` and is now `0x5ffe80`. `rip` was `0x7ff66e8a146b` and is now `0x7ff66e8a146c`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe80`, holds `40 70 8a 6e f6 7f 00 00`. As a number that is `0x7ff66e8a7040`.

#### Step 2 of 186, line 75: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x7ff66e8a146c <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a7170     140696393249136        r8  0x6f6d60           7302496              * rip    0x7ff66e8a146e     <main+3>
  rbx 0x7ff66e8a7040     140696393248832        r9  0x6f2db8           7286200                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe78           0x5ffe78               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
0x5ffe88:    0x00007ff66e8a10c9    0x00007ff600000002
0x5ffe98:    0x00007ff600000002    0x00007ffd15fe9e20
0x5ffea8:    0x00007ff66e8a14c0    0x00000000005ffedc
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x5ffe80` becomes `0x5ffe78`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x5ffe80` and is now `0x5ffe78`. `rip` was `0x7ff66e8a146c` and is now `0x7ff66e8a146e`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe78`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 3 of 186, line 76: `sub rsp, 40`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x7ff66e8a146e <main+3>:    sub    rsp,0x28
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a7170     140696393249136        r8  0x6f6d60           7302496              * rip    0x7ff66e8a1472     <main+7>
  rbx 0x7ff66e8a7040     140696393248832        r9  0x6f2db8           7286200                eflags 0x206              [ PF IF ]
  rcx 0x1                1                      r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** `rsp` held 6291064 (in hex `0x5ffe78`). The processor calculates 6291064 − 40 = 6291024 and puts the result into `rsp`. It makes room on the stack: 40 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x5ffe78` and is now `0x5ffe50`. `rip` was `0x7ff66e8a146e` and is now `0x7ff66e8a1472`. The instruction is 4 bytes long (`48 83 ec 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 186, line 77: `xor ebx, ebx`

*begin with word 0*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1472 <main+7>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a7170     140696393249136        r8  0x6f6d60           7302496              * rip    0x7ff66e8a1474     <main.main_Next>
* rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0x6e8a7040`.
- **Registers:**  `rbx` was `0x7ff66e8a7040` and is now `0x0`. `rip` was `0x7ff66e8a1472` and is now `0x7ff66e8a1474`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 186, line 79: `lea rax, [Words]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1474 <main.main_Next>:    lea    rax,[rip+0x1b98]        # 0x7ff66e8a3013 <Words>
(gdb) stepi
(gdb) info registers
* rax 0x7ff66e8a3013     140696393232403        r8  0x6f6d60           7302496              * rip    0x7ff66e8a147b     <main.main_Next+7>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x1                1                      ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff66e8a3013` goes into `rax`. This is the address of `Words`.
- **Registers:**  `rax` was `0x7ff66e8a7170` and is now `0x7ff66e8a3013`. `rip` was `0x7ff66e8a1474` and is now `0x7ff66e8a147b`. The instruction is 7 bytes long (`48 8d 05 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 186, line 80: `mov r12, [rax+rbx*8]`

*load address of one word*

```text
(gdb) x/i $rip
=> 0x7ff66e8a147b <main.main_Next+7>:    mov    r12,QWORD PTR [rax+rbx*8]
(gdb) x/8xb 0x7ff66e8a3013
0x7ff66e8a3013 <Words>:    0x00    0x30    0x8a    0x6e    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a3013     140696393232403        r8  0x6f6d60           7302496              * rip    0x7ff66e8a147f     <main.main_Next+11>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x1                1                      r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
(gdb) x/8xb 0x7ff66e8a3013
0x7ff66e8a3013 <Words>:    0x00    0x30    0x8a    0x6e    0xf6    0x7f    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff66e8a3013` and `rbx` holds `0`. It calculates `rax+rbx*8` and gets `0x7ff66e8a3013`. That is the place that we call `Words`. It copies 8 bytes from the memory at `[rax+rbx*8]` into `r12`. The number is `0x7ff66e8a3000`. Before, `r12` held `1`. That old number is gone now. The memory at `[rax+rbx*8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x1` and is now `0x7ff66e8a3000`. `rip` was `0x7ff66e8a147b` and is now `0x7ff66e8a147f`. The instruction is 4 bytes long (`4c 8b 24 d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3013` (`Words`): `00 30 8a 6e f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff66e8a3000`.

#### Step 7 of 186, line 81: `mov rcx, r12`

*load it as the parameter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a147f <main.main_Next+11>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a3013     140696393232403        r8  0x6f6d60           7302496              * rip    0x7ff66e8a1482     <main.main_Next+14>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
* rcx 0x7ff66e8a3000     140696393232384        r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is `0x7ff66e8a3000`. Before, `rcx` held `1`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x1` and is now `0x7ff66e8a3000`. `rip` was `0x7ff66e8a147f` and is now `0x7ff66e8a1482`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 186, line 82: `call Hash`

*make a number*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1482 <main.main_Next+14>:    call   0x7ff66e8a1450 <Hash.Hash_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a3013     140696393232403        r8  0x6f6d60           7302496              * rip    0x7ff66e8a1450     <Hash.Hash_Start>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3000     140696393232384        r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff66e8a1487`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Hash`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff66e8a1482` and is now `0x7ff66e8a1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `87 14 8a 6e f6 7f 00 00`. As a number that is `0x7ff66e8a1487`.

#### Step 9 of 186, line 52: `mov eax, 5381`

*begin with any number*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1450 <Hash.Hash_Start>:    mov    eax,0x1505
(gdb) stepi
(gdb) info registers
* rax 0x1505             5381                   r8  0x6f6d60           7302496              * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3000     140696393232384        r10 0x2a1c8404bf10     46301962354448         cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It puts the number 5381 (in hex `0x1505`) into `eax`. That fills 4 bytes. Before, `eax` held `0x6e8a3013`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff66e8a3013` and is now `0x1505`. `rip` was `0x7ff66e8a1450` and is now `0x7ff66e8a1455`. The instruction is 5 bytes long (`b8 05 15 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3000
0x7ff66e8a3000 <__data_start__>:    0x6b
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r8  0x6f6d60           7302496              * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3000     140696393232384      * r10 0x6b               107                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3000
0x7ff66e8a3000 <__data_start__>:    0x6b
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3000`. That is the address: `0x7ff66e8a3000`. That is the place that we call `Word_0`. It takes the small number 107 (in hex `0x6b`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 107 (in hex `0x6b`).
- **Registers:**  `r10` was `0x2a1c8404bf10` and is now `0x6b`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3000` (`Word_0`): `6b`. The lowest byte stands first. Reading does not change them.

#### Step 11 of 186, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1459 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r8  0x6f6d60           7302496              * rip    0x7ff66e8a145d     <Hash.Hash_Next+8>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3000     140696393232384        r10 0x6b               107                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `cmp` compares `r10d`, which holds 107 (in hex `0x6b`), with the number `0`. Secretly it subtracts: 107 − 0 = 107. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a1459` and is now `0x7ff66e8a145d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 186, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145d <Hash.Hash_Next+8>:    je     0x7ff66e8a146a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r8  0x6f6d60           7302496              * rip    0x7ff66e8a145f     <Hash.Hash_Next+10>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3000     140696393232384        r10 0x6b               107                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff66e8a145d` and is now `0x7ff66e8a145f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 186, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0x2b5a5            177573                 r8  0x6f6d60           7302496              * rip    0x7ff66e8a1462     <Hash.Hash_Next+13>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3000     140696393232384        r10 0x6b               107                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It multiplies with a sign: 5381 × 33 = 177573. The result goes into `eax`.
- **Registers:**  `rax` was `0x1505` and is now `0x2b5a5`. `rip` was `0x7ff66e8a145f` and is now `0x7ff66e8a1462`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 186, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1462 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x2b610            177680                 r8  0x6f6d60           7302496              * rip    0x7ff66e8a1465     <Hash.Hash_Next+16>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x212              [ AF IF ]
  rcx 0x7ff66e8a3000     140696393232384        r10 0x6b               107                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `eax` held 177573 (in hex `0x2b5a5`). `r10d` holds 107 (in hex `0x6b`). The processor calculates 177573 + 107 = 177680 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2b5a5` and is now `0x2b610`. `rip` was `0x7ff66e8a1462` and is now `0x7ff66e8a1465`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 186, line 59: `inc rcx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1465 <Hash.Hash_Next+16>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r8  0x6f6d60           7302496              * rip    0x7ff66e8a1468     <Hash.Hash_Next+19>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x202              [ IF ]
* rcx 0x7ff66e8a3001     140696393232385        r10 0x6b               107                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `rcx` held `0x7ff66e8a3000`. `inc` adds 1, and now it holds `0x7ff66e8a3001`.
- **Registers:**  `rcx` was `0x7ff66e8a3000` and is now `0x7ff66e8a3001`. `rip` was `0x7ff66e8a1465` and is now `0x7ff66e8a1468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 186, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1468 <Hash.Hash_Next+19>:    jmp    0x7ff66e8a1455 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r8  0x6f6d60           7302496              * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3001     140696393232385        r10 0x6b               107                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff66e8a1468` and is now `0x7ff66e8a1455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3001
0x7ff66e8a3001 <__data_start__+1>:    0x65
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r8  0x6f6d60           7302496              * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3001     140696393232385      * r10 0x65               101                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3001
0x7ff66e8a3001 <__data_start__+1>:    0x65
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3001`. That is the address: `0x7ff66e8a3001`. That is the place that we call `Word_0+1`. It takes the small number 101 (in hex `0x65`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 101 (in hex `0x65`).
- **Registers:**  `r10` was `0x6b` and is now `0x65`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3001` (`Word_0+1`): `65`. The lowest byte stands first. Reading does not change them.

#### Step 18 of 186, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1459 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r8  0x6f6d60           7302496              * rip    0x7ff66e8a145d     <Hash.Hash_Next+8>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3001     140696393232385        r10 0x65               101                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `cmp` compares `r10d`, which holds 101 (in hex `0x65`), with the number `0`. Secretly it subtracts: 101 − 0 = 101. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a1459` and is now `0x7ff66e8a145d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 186, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145d <Hash.Hash_Next+8>:    je     0x7ff66e8a146a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2b610            177680                 r8  0x6f6d60           7302496              * rip    0x7ff66e8a145f     <Hash.Hash_Next+10>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3001     140696393232385        r10 0x65               101                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff66e8a145d` and is now `0x7ff66e8a145f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 186, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0x597810           5863440                r8  0x6f6d60           7302496              * rip    0x7ff66e8a1462     <Hash.Hash_Next+13>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3001     140696393232385        r10 0x65               101                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It multiplies with a sign: 177680 × 33 = 5863440. The result goes into `eax`.
- **Registers:**  `rax` was `0x2b610` and is now `0x597810`. `rip` was `0x7ff66e8a145f` and is now `0x7ff66e8a1462`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 186, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1462 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x597875           5863541                r8  0x6f6d60           7302496              * rip    0x7ff66e8a1465     <Hash.Hash_Next+16>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3001     140696393232385        r10 0x65               101                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `eax` held 5863440 (in hex `0x597810`). `r10d` holds 101 (in hex `0x65`). The processor calculates 5863440 + 101 = 5863541 and puts the result into `eax`.
- **Registers:**  `rax` was `0x597810` and is now `0x597875`. `rip` was `0x7ff66e8a1462` and is now `0x7ff66e8a1465`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 186, line 59: `inc rcx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1465 <Hash.Hash_Next+16>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r8  0x6f6d60           7302496              * rip    0x7ff66e8a1468     <Hash.Hash_Next+19>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
* rcx 0x7ff66e8a3002     140696393232386        r10 0x65               101                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `rcx` held `0x7ff66e8a3001`. `inc` adds 1, and now it holds `0x7ff66e8a3002`.
- **Registers:**  `rcx` was `0x7ff66e8a3001` and is now `0x7ff66e8a3002`. `rip` was `0x7ff66e8a1465` and is now `0x7ff66e8a1468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 186, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1468 <Hash.Hash_Next+19>:    jmp    0x7ff66e8a1455 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r8  0x6f6d60           7302496              * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3002     140696393232386        r10 0x65               101                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff66e8a1468` and is now `0x7ff66e8a1455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3002
0x7ff66e8a3002 <__data_start__+2>:    0x79
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r8  0x6f6d60           7302496              * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3002     140696393232386      * r10 0x79               121                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3002
0x7ff66e8a3002 <__data_start__+2>:    0x79
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3002`. That is the address: `0x7ff66e8a3002`. That is the place that we call `Word_0+2`. It takes the small number 121 (in hex `0x79`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 121 (in hex `0x79`).
- **Registers:**  `r10` was `0x65` and is now `0x79`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3002` (`Word_0+2`): `79`. The lowest byte stands first. Reading does not change them.

#### Step 25 of 186, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1459 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r8  0x6f6d60           7302496              * rip    0x7ff66e8a145d     <Hash.Hash_Next+8>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3002     140696393232386        r10 0x79               121                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `cmp` compares `r10d`, which holds 121 (in hex `0x79`), with the number `0`. Secretly it subtracts: 121 − 0 = 121. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a1459` and is now `0x7ff66e8a145d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 186, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145d <Hash.Hash_Next+8>:    je     0x7ff66e8a146a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x597875           5863541                r8  0x6f6d60           7302496              * rip    0x7ff66e8a145f     <Hash.Hash_Next+10>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3002     140696393232386        r10 0x79               121                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff66e8a145d` and is now `0x7ff66e8a145f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 186, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0xb888715          193496853              r8  0x6f6d60           7302496              * rip    0x7ff66e8a1462     <Hash.Hash_Next+13>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3002     140696393232386        r10 0x79               121                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It multiplies with a sign: 5863541 × 33 = 193496853. The result goes into `eax`.
- **Registers:**  `rax` was `0x597875` and is now `0xb888715`. `rip` was `0x7ff66e8a145f` and is now `0x7ff66e8a1462`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 186, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1462 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a1465     <Hash.Hash_Next+16>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3002     140696393232386        r10 0x79               121                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `eax` held 193496853 (in hex `0xb888715`). `r10d` holds 121 (in hex `0x79`). The processor calculates 193496853 + 121 = 193496974 and puts the result into `eax`.
- **Registers:**  `rax` was `0xb888715` and is now `0xb88878e`. `rip` was `0x7ff66e8a1462` and is now `0x7ff66e8a1465`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 186, line 59: `inc rcx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1465 <Hash.Hash_Next+16>:    inc    rcx
(gdb) stepi
[New Thread 24380.0x3870]
(gdb) info registers
  rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a1468     <Hash.Hash_Next+19>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x206              [ PF IF ]
* rcx 0x7ff66e8a3003     140696393232387        r10 0x79               121                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `rcx` held `0x7ff66e8a3002`. `inc` adds 1, and now it holds `0x7ff66e8a3003`.
- **Registers:**  `rcx` was `0x7ff66e8a3002` and is now `0x7ff66e8a3003`. `rip` was `0x7ff66e8a1465` and is now `0x7ff66e8a1468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 186, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1468 <Hash.Hash_Next+19>:    jmp    0x7ff66e8a1455 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x79               121                    cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff66e8a1468` and is now `0x7ff66e8a1455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3003
0x7ff66e8a3003 <__data_start__+3>:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3003     140696393232387      * r10 0x0                0                      cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3003
0x7ff66e8a3003 <__data_start__+3>:    0x00
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3003`. That is the address: `0x7ff66e8a3003`. That is the place that we call `Word_0+3`. It takes the small number `0` from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x79` and is now `0x0`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3003` (`Word_0+3`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 186, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1459 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a145d     <Hash.Hash_Next+8>
  rbx 0x0                0                      r9  0x6f2db8           7286200              * eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x0                0                      cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `cmp` compares `r10d`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a1459` and is now `0x7ff66e8a145d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 186, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145d <Hash.Hash_Next+8>:    je     0x7ff66e8a146a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a146a     <Hash.Hash_Done>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x0                0                      cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x0000000000000001    0x00007ffd15fe9e20
0x5ffe68:    0x00000000005ffe90    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Hash_Done`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x7ff66e8a145d` and is now `0x7ff66e8a146a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 186, line 62: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x7ff66e8a146a <Hash.Hash_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a1487     <main.main_Next+19>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x0                0                      cs     0x33               51
  rdx 0x6f8f90           7311248                r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ff66e8a1487`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x5ffe48` and is now `0x5ffe50`. `rip` was `0x7ff66e8a146a` and is now `0x7ff66e8a1487`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x5ffe48`. There stood `87 14 8a 6e f6 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 35 of 186, line 83: `mov rdx, r12`

*load address of the word*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1487 <main.main_Next+19>:    mov    rdx,r12
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0x6f6d60           7302496              * rip    0x7ff66e8a148a     <main.main_Next+22>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x0                0                      cs     0x33               51
* rdx 0x7ff66e8a3000     140696393232384        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It copies 8 bytes from `r12` into `rdx`. The number is `0x7ff66e8a3000`. Before, `rdx` held `0x6f8f90`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x6f8f90` and is now `0x7ff66e8a3000`. `rip` was `0x7ff66e8a1487` and is now `0x7ff66e8a148a`. The instruction is 3 bytes long (`4c 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 186, line 84: `mov r8d, eax`

*load the number*

```text
(gdb) x/i $rip
=> 0x7ff66e8a148a <main.main_Next+22>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974            * r8  0xb88878e          193496974            * rip    0x7ff66e8a148d     <main.main_Next+25>
  rbx 0x0                0                      r9  0x6f2db8           7286200                eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff66e8a3000     140696393232384        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is 193496974 (in hex `0xb88878e`). Before, `r8d` held `0x6f6d60`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x6f6d60` and is now `0xb88878e`. `rip` was `0x7ff66e8a148a` and is now `0x7ff66e8a148d`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 186, line 85: `mov r9d, eax`

*load it again*

```text
(gdb) x/i $rip
=> 0x7ff66e8a148d <main.main_Next+25>:    mov    r9d,eax
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0xb88878e          193496974            * rip    0x7ff66e8a1490     <main.main_Next+28>
  rbx 0x0                0                    * r9  0xb88878e          193496974              eflags 0x246              [ PF ZF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff66e8a3000     140696393232384        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It copies 4 bytes from `eax` into `r9d`. The number is 193496974 (in hex `0xb88878e`). Before, `r9d` held `0x6f2db8`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x6f2db8` and is now `0xb88878e`. `rip` was `0x7ff66e8a148d` and is now `0x7ff66e8a1490`. The instruction is 3 bytes long (`41 89 c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 186, line 86: `and r9d, 7`

*keep the lowest 3 bits*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1490 <main.main_Next+28>:    and    r9d,0x7
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0xb88878e          193496974            * rip    0x7ff66e8a1494     <main.main_Next+32>
  rbx 0x0                0                    * r9  0x6                6                    * eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3003     140696393232387        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff66e8a3000     140696393232384        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 1011 1000 1000 1000 0111 1000 1110 first0000 0000 0000 0000 0000 0000 0000 0111 second0000 0000 0000 0000 0000 0000 0000 0110 result = 6`
- **Registers:**  `r9` was `0xb88878e` and is now `0x6`. `rip` was `0x7ff66e8a1490` and is now `0x7ff66e8a1494`. The instruction is 4 bytes long (`41 83 e1 07`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 186, line 87: `lea rcx, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1494 <main.main_Next+32>:    lea    rcx,[rip+0x1b98]        # 0x7ff66e8a3033 <Text>
(gdb) stepi
(gdb) info registers
  rax 0xb88878e          193496974              r8  0xb88878e          193496974            * rip    0x7ff66e8a149b     <main.main_Next+39>
  rbx 0x0                0                      r9  0x6                6                      eflags 0x206              [ PF IF ]
* rcx 0x7ff66e8a3033     140696393232435        r10 0x0                0                      cs     0x33               51
  rdx 0x7ff66e8a3000     140696393232384        r11 0x5ffe88           6291080                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x0000000000000001
0x5ffe60:    0x00007ffd15fe9e20    0x00000000005ffe90
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff66e8a3033` goes into `rcx`. This is the address of `Text`.
- **Registers:**  `rcx` was `0x7ff66e8a3003` and is now `0x7ff66e8a3033`. `rip` was `0x7ff66e8a1494` and is now `0x7ff66e8a149b`. The instruction is 7 bytes long (`48 8d 0d 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 186, line 88: `call printf`

*show it*

```text
(gdb) x/i $rip
=> 0x7ff66e8a149b <main.main_Next+39>:    call   0x7ff66e8a2600 <printf>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a14a0     <main.main_Next+44>
  rbx 0x0                0                    * r9  0x2042             8258                   eflags 0x206              [ PF IF ]
* rcx 0x5ffda0           6290848              * r10 0x5ffa6f           6290031                cs     0x33               51
* rdx 0x10000            65536                * r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x00007ff66e8a3000
0x5ffe60:    0x000000000b88878e    0x0000000000000006
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It calls a function that we did not write: `printf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xb88878e` and is now `0x18`. `rcx` was `0x7ff66e8a3033` and is now `0x5ffda0`. `rdx` was `0x7ff66e8a3000` and is now `0x10000`. `r8` was `0xb88878e` and is now `0x7ffffffffffffffc`. `r9` was `0x6` and is now `0x2042`. `r10` was `0x0` and is now `0x5ffa6f`. `r11` was `0x5ffe88` and is now `0x5ffca0`. `rip` was `0x7ff66e8a149b` and is now `0x7ff66e8a14a0`. The instruction is 5 bytes long (`e8 60 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 186, line 89: `inc ebx`

*go to the next word*

```text
(gdb) x/i $rip
=> 0x7ff66e8a14a0 <main.main_Next+44>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a14a2     <main.main_Next+46>
* rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x00007ff66e8a3000
0x5ffe60:    0x000000000b88878e    0x0000000000000006
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x7ff66e8a14a0` and is now `0x7ff66e8a14a2`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 186, line 90: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x7ff66e8a14a2 <main.main_Next+46>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a14a5     <main.main_Next+49>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x00007ff66e8a3000
0x5ffe60:    0x000000000b88878e    0x0000000000000006
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a14a2` and is now `0x7ff66e8a14a5`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 186, line 91: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x7ff66e8a14a5 <main.main_Next+49>:    jl     0x7ff66e8a1474 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1474     <main.main_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x00007ff66e8a3000
0x5ffe60:    0x000000000b88878e    0x0000000000000006
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x7ff66e8a14a5` and is now `0x7ff66e8a1474`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 186, line 79: `lea rax, [Words]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1474 <main.main_Next>:    lea    rax,[rip+0x1b98]        # 0x7ff66e8a3013 <Words>
(gdb) stepi
(gdb) info registers
* rax 0x7ff66e8a3013     140696393232403        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a147b     <main.main_Next+7>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3000     140696393232384        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x00007ff66e8a3000
0x5ffe60:    0x000000000b88878e    0x0000000000000006
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x7ff66e8a3013` goes into `rax`. This is the address of `Words`.
- **Registers:**  `rax` was `0x18` and is now `0x7ff66e8a3013`. `rip` was `0x7ff66e8a1474` and is now `0x7ff66e8a147b`. The instruction is 7 bytes long (`48 8d 05 98 1b 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 186, line 80: `mov r12, [rax+rbx*8]`

*load address of one word*

```text
(gdb) x/i $rip
=> 0x7ff66e8a147b <main.main_Next+7>:    mov    r12,QWORD PTR [rax+rbx*8]
(gdb) x/8xb 0x7ff66e8a301b
0x7ff66e8a301b <Words+8>:    0x04    0x30    0x8a    0x6e    0xf6    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a3013     140696393232403        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a147f     <main.main_Next+11>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x5ffda0           6290848                r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                    * r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x00007ff66e8a3000
0x5ffe60:    0x000000000b88878e    0x0000000000000006
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
(gdb) x/8xb 0x7ff66e8a301b
0x7ff66e8a301b <Words+8>:    0x04    0x30    0x8a    0x6e    0xf6    0x7f    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x7ff66e8a3013` and `rbx` holds `1`. It calculates `rax+rbx*8` and gets `0x7ff66e8a301b`. That is the place that we call `Words+8`. It copies 8 bytes from the memory at `[rax+rbx*8]` into `r12`. The number is `0x7ff66e8a3004`. Before, `r12` held `0x7ff66e8a3000`. That old number is gone now. The memory at `[rax+rbx*8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7ff66e8a3000` and is now `0x7ff66e8a3004`. `rip` was `0x7ff66e8a147b` and is now `0x7ff66e8a147f`. The instruction is 4 bytes long (`4c 8b 24 d8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a301b` (`Words+8`): `04 30 8a 6e f6 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7ff66e8a3004`.

#### Step 46 of 186, line 81: `mov rcx, r12`

*load it as the parameter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a147f <main.main_Next+11>:    mov    rcx,r12
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a3013     140696393232403        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1482     <main.main_Next+14>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
* rcx 0x7ff66e8a3004     140696393232388        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe50           0x5ffe50               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe50:    0x00007ff66e8a7040    0x00007ff66e8a3000
0x5ffe60:    0x000000000b88878e    0x0000000000000006
0x5ffe70:    0x00000000005ffea0    0x0000000000000001
0x5ffe80:    0x00007ff66e8a7040    0x00007ff66e8a10c9
```

- **What:** It copies 8 bytes from `r12` into `rcx`. The number is `0x7ff66e8a3004`. Before, `rcx` held `0x5ffda0`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rcx` was `0x5ffda0` and is now `0x7ff66e8a3004`. `rip` was `0x7ff66e8a147f` and is now `0x7ff66e8a1482`. The instruction is 3 bytes long (`4c 89 e1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 186, line 82: `call Hash`

*make a number*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1482 <main.main_Next+14>:    call   0x7ff66e8a1450 <Hash.Hash_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ff66e8a3013     140696393232403        r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1450     <Hash.Hash_Start>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff66e8a3004     140696393232388        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
* rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It does two things. First it writes the way back onto the stack: `0x7ff66e8a1487`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Hash`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x5ffe50` and is now `0x5ffe48`. `rip` was `0x7ff66e8a1482` and is now `0x7ff66e8a1450`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x5ffe48`, holds `87 14 8a 6e f6 7f 00 00`. As a number that is `0x7ff66e8a1487`.

#### Step 48 of 186, line 52: `mov eax, 5381`

*begin with any number*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1450 <Hash.Hash_Start>:    mov    eax,0x1505
(gdb) stepi
(gdb) info registers
* rax 0x1505             5381                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff66e8a3004     140696393232388        r10 0x5ffa6f           6290031                cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It puts the number 5381 (in hex `0x1505`) into `eax`. That fills 4 bytes. Before, `eax` held `0x6e8a3013`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ff66e8a3013` and is now `0x1505`. `rip` was `0x7ff66e8a1450` and is now `0x7ff66e8a1455`. The instruction is 5 bytes long (`b8 05 15 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3004
0x7ff66e8a3004 <Word_1>:    0x6c
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x293              [ CF AF SF IF ]
  rcx 0x7ff66e8a3004     140696393232388      * r10 0x6c               108                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3004
0x7ff66e8a3004 <Word_1>:    0x6c
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3004`. That is the address: `0x7ff66e8a3004`. That is the place that we call `Word_1`. It takes the small number 108 (in hex `0x6c`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 108 (in hex `0x6c`).
- **Registers:**  `r10` was `0x5ffa6f` and is now `0x6c`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3004` (`Word_1`): `6c`. The lowest byte stands first. Reading does not change them.

#### Step 50 of 186, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1459 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a145d     <Hash.Hash_Next+8>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3004     140696393232388        r10 0x6c               108                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `cmp` compares `r10d`, which holds 108 (in hex `0x6c`), with the number `0`. Secretly it subtracts: 108 − 0 = 108. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a1459` and is now `0x7ff66e8a145d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 186, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145d <Hash.Hash_Next+8>:    je     0x7ff66e8a146a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x1505             5381                   r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a145f     <Hash.Hash_Next+10>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3004     140696393232388        r10 0x6c               108                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff66e8a145d` and is now `0x7ff66e8a145f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 186, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0x2b5a5            177573                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1462     <Hash.Hash_Next+13>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3004     140696393232388        r10 0x6c               108                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It multiplies with a sign: 5381 × 33 = 177573. The result goes into `eax`.
- **Registers:**  `rax` was `0x1505` and is now `0x2b5a5`. `rip` was `0x7ff66e8a145f` and is now `0x7ff66e8a1462`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 186, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1462 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x2b611            177681                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1465     <Hash.Hash_Next+16>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x216              [ PF AF IF ]
  rcx 0x7ff66e8a3004     140696393232388        r10 0x6c               108                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `eax` held 177573 (in hex `0x2b5a5`). `r10d` holds 108 (in hex `0x6c`). The processor calculates 177573 + 108 = 177681 and puts the result into `eax`.
- **Registers:**  `rax` was `0x2b5a5` and is now `0x2b611`. `rip` was `0x7ff66e8a1462` and is now `0x7ff66e8a1465`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 186, line 59: `inc rcx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1465 <Hash.Hash_Next+16>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x2b611            177681                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1468     <Hash.Hash_Next+19>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x7ff66e8a3005     140696393232389        r10 0x6c               108                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `rcx` held `0x7ff66e8a3004`. `inc` adds 1, and now it holds `0x7ff66e8a3005`.
- **Registers:**  `rcx` was `0x7ff66e8a3004` and is now `0x7ff66e8a3005`. `rip` was `0x7ff66e8a1465` and is now `0x7ff66e8a1468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 186, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1468 <Hash.Hash_Next+19>:    jmp    0x7ff66e8a1455 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0x2b611            177681                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3005     140696393232389        r10 0x6c               108                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff66e8a1468` and is now `0x7ff66e8a1455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3005
0x7ff66e8a3005 <Word_1+1>:    0x61
(gdb) stepi
(gdb) info registers
  rax 0x2b611            177681                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3005     140696393232389      * r10 0x61               97                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3005
0x7ff66e8a3005 <Word_1+1>:    0x61
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3005`. That is the address: `0x7ff66e8a3005`. That is the place that we call `Word_1+1`. It takes the small number 97 (in hex `0x61`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 97 (in hex `0x61`).
- **Registers:**  `r10` was `0x6c` and is now `0x61`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3005` (`Word_1+1`): `61`. The lowest byte stands first. Reading does not change them.

#### Step 57 of 186, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1459 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x2b611            177681                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a145d     <Hash.Hash_Next+8>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3005     140696393232389        r10 0x61               97                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `cmp` compares `r10d`, which holds 97 (in hex `0x61`), with the number `0`. Secretly it subtracts: 97 − 0 = 97. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a1459` and is now `0x7ff66e8a145d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 186, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145d <Hash.Hash_Next+8>:    je     0x7ff66e8a146a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x2b611            177681                 r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a145f     <Hash.Hash_Next+10>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3005     140696393232389        r10 0x61               97                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff66e8a145d` and is now `0x7ff66e8a145f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 186, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0x597831           5863473                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1462     <Hash.Hash_Next+13>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3005     140696393232389        r10 0x61               97                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It multiplies with a sign: 177681 × 33 = 5863473. The result goes into `eax`.
- **Registers:**  `rax` was `0x2b611` and is now `0x597831`. `rip` was `0x7ff66e8a145f` and is now `0x7ff66e8a1462`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 186, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1462 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0x597892           5863570                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1465     <Hash.Hash_Next+16>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3005     140696393232389        r10 0x61               97                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `eax` held 5863473 (in hex `0x597831`). `r10d` holds 97 (in hex `0x61`). The processor calculates 5863473 + 97 = 5863570 and puts the result into `eax`.
- **Registers:**  `rax` was `0x597831` and is now `0x597892`. `rip` was `0x7ff66e8a1462` and is now `0x7ff66e8a1465`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 186, line 59: `inc rcx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1465 <Hash.Hash_Next+16>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0x597892           5863570                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1468     <Hash.Hash_Next+19>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
* rcx 0x7ff66e8a3006     140696393232390        r10 0x61               97                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `rcx` held `0x7ff66e8a3005`. `inc` adds 1, and now it holds `0x7ff66e8a3006`.
- **Registers:**  `rcx` was `0x7ff66e8a3005` and is now `0x7ff66e8a3006`. `rip` was `0x7ff66e8a1465` and is now `0x7ff66e8a1468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 186, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1468 <Hash.Hash_Next+19>:    jmp    0x7ff66e8a1455 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0x597892           5863570                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3006     140696393232390        r10 0x61               97                     cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff66e8a1468` and is now `0x7ff66e8a1455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3006
0x7ff66e8a3006 <Word_1+2>:    0x6d
(gdb) stepi
(gdb) info registers
  rax 0x597892           5863570                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3006     140696393232390      * r10 0x6d               109                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3006
0x7ff66e8a3006 <Word_1+2>:    0x6d
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3006`. That is the address: `0x7ff66e8a3006`. That is the place that we call `Word_1+2`. It takes the small number 109 (in hex `0x6d`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 109 (in hex `0x6d`).
- **Registers:**  `r10` was `0x61` and is now `0x6d`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3006` (`Word_1+2`): `6d`. The lowest byte stands first. Reading does not change them.

#### Step 64 of 186, line 55: `cmp r10d, 0`

*is this the end?*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1459 <Hash.Hash_Next+4>:    cmp    r10d,0x0
(gdb) stepi
(gdb) info registers
  rax 0x597892           5863570                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a145d     <Hash.Hash_Next+8>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3006     140696393232390        r10 0x6d               109                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `cmp` compares `r10d`, which holds 109 (in hex `0x6d`), with the number `0`. Secretly it subtracts: 109 − 0 = 109. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x7ff66e8a1459` and is now `0x7ff66e8a145d`. The instruction is 4 bytes long (`41 83 fa 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 186, line 56: `je .Hash_Done`

*yes, stop*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145d <Hash.Hash_Next+8>:    je     0x7ff66e8a146a <Hash.Hash_Done>
(gdb) stepi
(gdb) info registers
  rax 0x597892           5863570                r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a145f     <Hash.Hash_Next+10>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3006     140696393232390        r10 0x6d               109                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x7ff66e8a145d` and is now `0x7ff66e8a145f`. The instruction is 2 bytes long (`74 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 186, line 57: `imul eax, eax, 33`

*mix the bits*

```text
(gdb) x/i $rip
=> 0x7ff66e8a145f <Hash.Hash_Next+10>:    imul   eax,eax,0x21
(gdb) stepi
(gdb) info registers
* rax 0xb888ad2          193497810              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1462     <Hash.Hash_Next+13>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3006     140696393232390        r10 0x6d               109                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** It multiplies with a sign: 5863570 × 33 = 193497810. The result goes into `eax`.
- **Registers:**  `rax` was `0x597892` and is now `0xb888ad2`. `rip` was `0x7ff66e8a145f` and is now `0x7ff66e8a1462`. The instruction is 3 bytes long (`6b c0 21`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 186, line 58: `add eax, r10d`

*add the letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1462 <Hash.Hash_Next+13>:    add    eax,r10d
(gdb) stepi
(gdb) info registers
* rax 0xb888b3f          193497919              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1465     <Hash.Hash_Next+16>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x206              [ PF IF ]
  rcx 0x7ff66e8a3006     140696393232390        r10 0x6d               109                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `eax` held 193497810 (in hex `0xb888ad2`). `r10d` holds 109 (in hex `0x6d`). The processor calculates 193497810 + 109 = 193497919 and puts the result into `eax`.
- **Registers:**  `rax` was `0xb888ad2` and is now `0xb888b3f`. `rip` was `0x7ff66e8a1462` and is now `0x7ff66e8a1465`. The instruction is 3 bytes long (`44 01 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 186, line 59: `inc rcx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1465 <Hash.Hash_Next+16>:    inc    rcx
(gdb) stepi
(gdb) info registers
  rax 0xb888b3f          193497919              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1468     <Hash.Hash_Next+19>
  rbx 0x1                1                      r9  0x2042             8258                 * eflags 0x202              [ IF ]
* rcx 0x7ff66e8a3007     140696393232391        r10 0x6d               109                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** `rcx` held `0x7ff66e8a3006`. `inc` adds 1, and now it holds `0x7ff66e8a3007`.
- **Registers:**  `rcx` was `0x7ff66e8a3006` and is now `0x7ff66e8a3007`. `rip` was `0x7ff66e8a1465` and is now `0x7ff66e8a1468`. The instruction is 3 bytes long (`48 ff c1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 186, line 60: `jmp .Hash_Next`

*repeat*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1468 <Hash.Hash_Next+19>:    jmp    0x7ff66e8a1455 <Hash.Hash_Next>
(gdb) stepi
(gdb) info registers
  rax 0xb888b3f          193497919              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1455     <Hash.Hash_Next>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3007     140696393232391        r10 0x6d               109                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
```

- **What:** This jump asks nothing. It always goes to `.Hash_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x7ff66e8a1468` and is now `0x7ff66e8a1455`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 186, line 54: `movzx r10d, byte [rcx]`

*load one letter*

```text
(gdb) x/i $rip
=> 0x7ff66e8a1455 <Hash.Hash_Next>:    movzx  r10d,BYTE PTR [rcx]
(gdb) x/1xb 0x7ff66e8a3007
0x7ff66e8a3007 <Word_1+3>:    0x70
(gdb) stepi
(gdb) info registers
  rax 0xb888b3f          193497919              r8  0x7ffffffffffffffc 9223372036854775804  * rip    0x7ff66e8a1459     <Hash.Hash_Next+4>
  rbx 0x1                1                      r9  0x2042             8258                   eflags 0x202              [ IF ]
  rcx 0x7ff66e8a3007     140696393232391      * r10 0x70               112                    cs     0x33               51
  rdx 0x10000            65536                  r11 0x5ffca0           6290592                ss     0x2b               43
  rsi 0x1                1                      r12 0x7ff66e8a3004     140696393232388        ds     0x2b               43
  rdi 0x3d               61                     r13 0x6f8f90           7311248                es     0x2b               43
  rbp 0x7ff66e8a7048     <__native_startup_s…   r14 0x0                0                      fs     0x53               83
  rsp 0x5ffe48           0x5ffe48               r15 0x6ede50           7265872                gs     0x2b               43
(gdb) x/8xg $rsp
0x5ffe48:    0x00007ff66e8a1487    0x00007ff66e8a7040
0x5ffe58:    0x00007ff66e8a3000    0x000000000b88878e
0x5ffe68:    0x0000000000000006    0x00000000005ffea0
0x5ffe78:    0x0000000000000001    0x00007ff66e8a7040
(gdb) x/1xb 0x7ff66e8a3007
0x7ff66e8a3007 <Word_1+3>:    0x70
```

- **What:** First the processor works out the address. `rcx` holds `0x7ff66e8a3007`. That is the address: `0x7ff66e8a3007`. That is the place that we call `Word_1+3`. It takes the small number 112 (in hex `0x70`) from the memory at `[rcx]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 112 (in hex `0x70`).
- **Registers:**  `r10` was `0x6d` and is now `0x70`. `rip` was `0x7ff66e8a1455` and is now `0x7ff66e8a1459`. The instruction is 4 bytes long (`44 0f b6 11`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7ff66e8a3007` (`Word_1+3`): `70`. The lowest byte stands first. Reading does not change them.

**This page shows the steps 18 to 150 of the 450 steps of `tree`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

**This page shows the steps 1 to 70 of the 186 steps of `hash`.** You find all of them in the extra book [41-links.pdf](../textbook/steps/41-links.pdf).

---

## More Programs

The extra book [41-links.pdf](../textbook/steps/41-links.pdf) shows the steps of the other programs of this chapter, too: `broken` (21), `fixed` (26), `height` (543), `order` (21), `snake` (454), `turn` (138).

[Back to Week 56](WEEK056.md)
